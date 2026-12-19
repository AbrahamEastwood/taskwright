using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;

namespace Taskwright.Api.IntegrationTests;

/// <summary>
/// Hosts the API in memory with an optionally injected database connection string,
/// so readiness tests can point the health check at a real or unreachable database.
/// </summary>
public sealed class ApiFactory : WebApplicationFactory<Program>
{
    public string? DatabaseConnectionString { get; init; }

    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        if (DatabaseConnectionString is not null)
        {
            builder.UseSetting("ConnectionStrings:Database", DatabaseConnectionString);
        }
    }
}
