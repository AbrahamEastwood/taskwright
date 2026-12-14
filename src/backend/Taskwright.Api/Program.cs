using Taskwright.ServiceDefaults;

var builder = WebApplication.CreateBuilder(args);
builder.Services.AddTaskwrightServiceDefaults();

var app = builder.Build();

app.MapTaskwrightHealthEndpoints();
app.MapGet("/", () => "Hello World!");

app.Run();

/// <summary>Exposes the entry point to <c>WebApplicationFactory</c> in the integration tests.</summary>
public partial class Program;
