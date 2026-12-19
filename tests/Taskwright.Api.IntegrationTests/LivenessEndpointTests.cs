using System.Net;
using Xunit;

namespace Taskwright.Api.IntegrationTests;

public sealed class LivenessEndpointTests(ApiFactory factory) : IClassFixture<ApiFactory>
{
    [Fact]
    public async Task Get_alive_returns_200_while_the_process_runs()
    {
        var client = factory.CreateClient();

        var response = await client.GetAsync("/alive");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
    }
}
