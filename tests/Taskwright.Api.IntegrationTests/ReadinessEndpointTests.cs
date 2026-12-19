using System.Net;
using Testcontainers.PostgreSql;
using Xunit;

namespace Taskwright.Api.IntegrationTests;

public sealed class ReadinessEndpointTests : IAsyncLifetime
{
    private PostgreSqlContainer? database;
    private ApiFactory? factoryWithDatabase;

    [Fact]
    public async Task Get_health_returns_200_when_the_database_is_reachable()
    {
        using var client = FactoryWithDatabase.CreateClient();

        var response = await client.GetAsync("/health");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
    }

    public async Task InitializeAsync()
    {
        try
        {
            database = new PostgreSqlBuilder("postgres:17-alpine").Build();
            await database.StartAsync();
        }
        catch (Exception exception)
        {
            throw new InvalidOperationException(
                "The reachable-database readiness test needs Docker to start a PostgreSQL container. "
                + "Start Docker and rerun the test project.",
                exception);
        }

        factoryWithDatabase = new ApiFactory
        {
            DatabaseConnectionString = database.GetConnectionString(),
        };
    }

    public async Task DisposeAsync()
    {
        factoryWithDatabase?.Dispose();
        if (database is not null)
        {
            await database.DisposeAsync();
        }
    }

    private ApiFactory FactoryWithDatabase => factoryWithDatabase
        ?? throw new InvalidOperationException("The test host was not initialized.");
}
