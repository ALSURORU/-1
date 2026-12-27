using MuseumApi.Services;

var builder = WebApplication.CreateBuilder(args);
builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();
builder.Services.AddHttpClient<MetMuseumService>(client =>
{
    client.BaseAddress = new Uri("https://collectionapi.metmuseum.org/");
    client.Timeout = TimeSpan.FromSeconds(20);
    client.DefaultRequestHeaders.UserAgent.ParseAdd("MuseumInYourPocket/1.0");
});
builder.Services.AddCors(options => options.AddPolicy("FlutterApp", policy =>
    policy.AllowAnyOrigin().AllowAnyHeader().AllowAnyMethod()));

var app = builder.Build();
if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}
app.UseCors("FlutterApp");
app.MapControllers();
app.Run();

// إتاحة نقطة الدخول لاختبارات التكامل مستقبلًا.
public partial class Program { }
