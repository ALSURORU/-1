using System.Text.Json;
using Microsoft.AspNetCore.Mvc;
using MuseumApi.Models;
using MuseumApi.Services;

namespace MuseumApi.Controllers;

[ApiController]
[Route("api/categories")]
public sealed class CategoriesController(MetMuseumService museum) : ControllerBase
{
    /// <summary>يعيد الأقسام الفعلية التي يوفرها The Met.</summary>
    [HttpGet]
    public async Task<IActionResult> Get(CancellationToken ct)
    {
        try
        {
            return Ok(await museum.GetDepartmentsAsync(ct));
        }
        catch (HttpRequestException)
        {
            return StatusCode(StatusCodes.Status502BadGateway,
                new ApiError("museum_unavailable", "تعذر تحميل أقسام المتحف. تحقق من الاتصال وحاول مجددًا."));
        }
        catch (TaskCanceledException) when (!ct.IsCancellationRequested)
        {
            return StatusCode(StatusCodes.Status504GatewayTimeout,
                new ApiError("museum_timeout", "انتهت مهلة تحميل أقسام المتحف."));
        }
        catch (InvalidDataException)
        {
            return StatusCode(StatusCodes.Status502BadGateway,
                new ApiError("invalid_museum_response", "استجابة الأقسام غير صالحة."));
        }
        catch (JsonException)
        {
            return StatusCode(StatusCodes.Status502BadGateway,
                new ApiError("invalid_museum_json", "تعذر قراءة بيانات أقسام المتحف."));
        }
    }
}
