using Taskwright.ServiceDefaults;

var builder = WebApplication.CreateBuilder(args);
builder.Services.AddTaskwrightServiceDefaults();
builder.Services.AddOpenApi();

var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    app.MapOpenApi().AllowAnonymous();
}

app.MapTaskwrightHealthEndpoints();
app.MapGet("/", () => "Hello World!").ExcludeFromDescription();

app.Run();

/// <summary>Exposes the entry point to <c>WebApplicationFactory</c> in the integration tests.</summary>
public partial class Program;
