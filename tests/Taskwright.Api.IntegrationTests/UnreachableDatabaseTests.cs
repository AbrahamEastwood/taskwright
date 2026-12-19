using System.Net;
using Xunit;

namespace Taskwright.Api.IntegrationTests;

public sealed class UnreachableDatabaseTests
{
    [Fact]
    public async Task Get_health_returns_503_when_the_database_is_unreachable()
    {
        using var unreachable = new ApiFactory
        {
            DatabaseConnectionString = "Host=127.0.0.1;Port=1;Username=postgres;Password=postgres;Timeout=2",
        };
        using var client = unreachable.CreateClient();

        var response = await client.GetAsync("/health");

        Assert.Equal(HttpStatusCode.ServiceUnavailable, response.StatusCode);
    }
}
