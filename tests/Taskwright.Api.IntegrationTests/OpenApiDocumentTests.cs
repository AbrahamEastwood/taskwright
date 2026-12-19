using System.Net;
using System.Text.Json;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Routing;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Xunit;

namespace Taskwright.Api.IntegrationTests;

public sealed class OpenApiDocumentTests(ApiFactory factory) : IClassFixture<ApiFactory>
{
    [Fact]
    public async Task Get_openapi_in_development_returns_200_valid_json_excluding_probes_and_root()
    {
        using var developmentFactory = factory.WithWebHostBuilder(
            builder => builder.UseEnvironment(Environments.Development));
        using var client = developmentFactory.CreateClient();

        var response = await client.GetAsync("/openapi/v1.json");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Equal("application/json", response.Content.Headers.ContentType?.MediaType);

        using var document = await JsonDocument.ParseAsync(await response.Content.ReadAsStreamAsync());
        var root = document.RootElement;

        Assert.True(root.TryGetProperty("openapi", out var version));
        Assert.False(string.IsNullOrWhiteSpace(version.GetString()));
        Assert.True(root.TryGetProperty("info", out _));
        Assert.True(root.TryGetProperty("paths", out var paths));
        Assert.False(paths.TryGetProperty("/health", out _));
        Assert.False(paths.TryGetProperty("/alive", out _));
        Assert.False(paths.TryGetProperty("/", out _));
    }

    [Fact]
    public async Task Get_openapi_in_production_returns_404()
    {
        using var productionFactory = factory.WithWebHostBuilder(
            builder => builder.UseEnvironment(Environments.Production));
        using var client = productionFactory.CreateClient();

        var response = await client.GetAsync("/openapi/v1.json");

        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
    }

    [Fact]
    public async Task Published_operations_define_unique_names_feature_tags_and_typed_schemas()
    {
        using var developmentFactory = factory.WithWebHostBuilder(
            builder => builder.UseEnvironment(Environments.Development));
        using var client = developmentFactory.CreateClient();

        var response = await client.GetAsync("/openapi/v1.json");
        response.EnsureSuccessStatusCode();

        using var document = await JsonDocument.ParseAsync(await response.Content.ReadAsStreamAsync());
        AssertAllOperationsHaveCompleteMetadata(document.RootElement);
    }

    [Fact]
    public async Task Typed_minimal_api_endpoint_renders_operation_name_feature_tag_and_schemas()
    {
        using var testEndpointFactory = factory.WithWebHostBuilder(builder =>
        {
            builder.UseEnvironment(Environments.Development);
            builder.ConfigureServices(services =>
                services.AddSingleton<IStartupFilter, SampleEndpointStartupFilter>());
        });
        using var client = testEndpointFactory.CreateClient();

        var response = await client.GetAsync("/openapi/v1.json");
        response.EnsureSuccessStatusCode();

        using var document = await JsonDocument.ParseAsync(await response.Content.ReadAsStreamAsync());
        var root = document.RootElement;

        AssertAllOperationsHaveCompleteMetadata(root);

        Assert.True(root.TryGetProperty("paths", out var paths));
        Assert.True(paths.TryGetProperty("/_test/items", out var pathItem));
        Assert.True(pathItem.TryGetProperty("post", out var operation));
        Assert.Equal("CreateSampleItem", operation.GetProperty("operationId").GetString());
        Assert.Contains(
            operation.GetProperty("tags").EnumerateArray(),
            tag => tag.GetString() == "SampleItems");
        Assert.True(operation.TryGetProperty("requestBody", out _));
        Assert.True(operation.GetProperty("responses").TryGetProperty("201", out _));
    }

    [Fact]
    public async Task Build_emits_openapi_artifact_matching_development_contract()
    {
        var artifactPath = Path.Combine(FindSolutionRoot(), "artifacts", "openapi", "openapi.json");
        Assert.True(File.Exists(artifactPath), $"Expected build-time OpenAPI artifact at '{artifactPath}'.");

        await using var artifactStream = File.OpenRead(artifactPath);
        using var artifactDocument = await JsonDocument.ParseAsync(artifactStream);

        using var developmentFactory = factory.WithWebHostBuilder(
            builder => builder.UseEnvironment(Environments.Development));
        using var client = developmentFactory.CreateClient();
        var response = await client.GetAsync("/openapi/v1.json");
        response.EnsureSuccessStatusCode();

        using var endpointDocument = await JsonDocument.ParseAsync(await response.Content.ReadAsStreamAsync());

        var artifactRoot = artifactDocument.RootElement;
        var endpointRoot = endpointDocument.RootElement;

        Assert.Equal(
            endpointRoot.GetProperty("openapi").GetString(),
            artifactRoot.GetProperty("openapi").GetString());
        Assert.True(JsonElement.DeepEquals(
            endpointRoot.GetProperty("info"),
            artifactRoot.GetProperty("info")));
        Assert.True(JsonElement.DeepEquals(
            endpointRoot.GetProperty("paths"),
            artifactRoot.GetProperty("paths")));

        var endpointHasComponents = endpointRoot.TryGetProperty("components", out var endpointComponents);
        var artifactHasComponents = artifactRoot.TryGetProperty("components", out var artifactComponents);
        Assert.Equal(endpointHasComponents, artifactHasComponents);
        if (endpointHasComponents)
        {
            Assert.True(JsonElement.DeepEquals(endpointComponents, artifactComponents));
        }
    }

    private static void AssertAllOperationsHaveCompleteMetadata(JsonElement openApiRoot)
    {
        Assert.True(openApiRoot.TryGetProperty("paths", out var paths));
        var operationIds = new HashSet<string>(StringComparer.Ordinal);

        foreach (var path in paths.EnumerateObject())
        {
            foreach (var method in path.Value.EnumerateObject())
            {
                if (!IsHttpMethod(method.Name))
                {
                    continue;
                }

                var operation = method.Value;
                Assert.True(
                    operation.TryGetProperty("operationId", out var operationIdElement),
                    $"Operation {method.Name.ToUpperInvariant()} {path.Name} is missing operationId.");

                var operationId = operationIdElement.GetString();
                Assert.False(string.IsNullOrWhiteSpace(operationId));
                Assert.True(
                    operationIds.Add(operationId),
                    $"Duplicate operationId '{operationId}' found on {method.Name.ToUpperInvariant()} {path.Name}.");

                Assert.True(
                    operation.TryGetProperty("tags", out var tagsElement) && tagsElement.GetArrayLength() > 0,
                    $"Operation {method.Name.ToUpperInvariant()} {path.Name} must define at least one feature tag.");

                foreach (var tag in tagsElement.EnumerateArray())
                {
                    var tagName = tag.GetString();
                    Assert.False(string.IsNullOrWhiteSpace(tagName));
                    Assert.NotEqual("Taskwright.Api", tagName);
                }

                if (operation.TryGetProperty("requestBody", out var requestBody))
                {
                    AssertContentHasTypedSchema(
                        requestBody,
                        $"Request body for {method.Name.ToUpperInvariant()} {path.Name}");
                }

                Assert.True(
                    operation.TryGetProperty("responses", out var responses) && responses.EnumerateObject().Any(),
                    $"Operation {method.Name.ToUpperInvariant()} {path.Name} must declare typed responses.");

                foreach (var response in responses.EnumerateObject())
                {
                    if (response.Name is "204" or "304")
                    {
                        continue;
                    }

                    AssertContentHasTypedSchema(
                        response.Value,
                        $"Response {response.Name} for {method.Name.ToUpperInvariant()} {path.Name}");
                }
            }
        }
    }

    private static void AssertContentHasTypedSchema(JsonElement container, string description)
    {
        Assert.True(
            container.TryGetProperty("content", out var content) && content.EnumerateObject().Any(),
            $"{description} must define typed content.");

        foreach (var mediaType in content.EnumerateObject())
        {
            Assert.True(
                mediaType.Value.TryGetProperty("schema", out var schema) && schema.EnumerateObject().Any(),
                $"{description} ({mediaType.Name}) must define a non-empty schema.");
        }
    }

    private static bool IsHttpMethod(string propertyName) =>
        propertyName is "get" or "put" or "post" or "delete" or "options" or "head" or "patch" or "trace";

    private static string FindSolutionRoot()
    {
        var directory = new DirectoryInfo(AppContext.BaseDirectory);
        while (directory is not null)
        {
            if (File.Exists(Path.Combine(directory.FullName, "Taskwright.sln")))
            {
                return directory.FullName;
            }

            directory = directory.Parent;
        }

        throw new InvalidOperationException("Could not locate Taskwright.sln above the test output directory.");
    }

    private sealed class SampleEndpointStartupFilter : IStartupFilter
    {
        public Action<IApplicationBuilder> Configure(Action<IApplicationBuilder> next) => app =>
        {
            app.UseRouting();
            app.UseEndpoints(endpoints =>
            {
                endpoints.MapPost(
                        "/_test/items",
                        (SampleItemRequest request) =>
                            TypedResults.Created($"/_test/items/{request.Title}", new SampleItemResponse(request.Title)))
                    .WithName("CreateSampleItem")
                    .WithTags("SampleItems");
            });

            next(app);
        };
    }

    private sealed record SampleItemRequest(string Title);

    private sealed record SampleItemResponse(string Title);
}
