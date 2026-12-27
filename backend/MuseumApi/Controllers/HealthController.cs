using Microsoft.AspNetCore.Mvc;

namespace MuseumApi.Controllers;

[ApiController]
[Route("api/health")]
public sealed class HealthController : ControllerBase
{
    // فحص جاهزية الخادم فقط، ولا يعني أن مصدر The Met متاح.
    [HttpGet]
    public IActionResult Get() => Ok(new { status = "healthy", service = "MuseumInYourPocket API" });
}
