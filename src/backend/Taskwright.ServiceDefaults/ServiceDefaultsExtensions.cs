using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Diagnostics.HealthChecks;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Routing;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Diagnostics.HealthChecks;

namespace Taskwright.ServiceDefaults;

/// <summary>
/// Cross-cutting API defaults owned by ServiceDefaults. #132 adds health checks only;
/// logging and resilience join this class with #221.
/// </summary>
public static class ServiceDefaultsExtensions
{
    public const string ReadinessTag = "ready";
    public const string LivenessTag = "live";

    public static IServiceCollection AddTaskwrightServiceDefaults(this IServiceCollection services)
    {
        services.AddHealthChecks()
            .AddCheck("self", () => HealthCheckResult.Healthy(), tags: [ReadinessTag, LivenessTag])
            .AddCheck<DatabaseHealthCheck>("database", tags: [ReadinessTag]);

        return services;
    }

    public static IEndpointRouteBuilder MapTaskwrightHealthEndpoints(this IEndpointRouteBuilder endpoints)
    {
        endpoints.MapHealthChecks("/health", new HealthCheckOptions
        {
            Predicate = registration => registration.Tags.Contains(ReadinessTag),
        }).AllowAnonymous();

        endpoints.MapHealthChecks("/alive", new HealthCheckOptions
        {
            Predicate = registration => registration.Tags.Contains(LivenessTag),
        }).AllowAnonymous();

        return endpoints;
    }
}
