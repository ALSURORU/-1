using System.Text.Json;
using Microsoft.AspNetCore.Mvc;
using MuseumApi.Models;
using MuseumApi.Services;
using MuseumApi.Validation;

namespace MuseumApi.Controllers;

[ApiController]
[Route("api/artworks")]
public sealed class ArtworksController(MetMuseumService museum) : ControllerBase
{
    /// <summary>يبحث عن معرفات القطع في مجموعة المتحف مع دعم تقسيم النتائج.</summary>
    [HttpGet("search")]
    public async Task<IActionResult> Search(
        [FromQuery] string? query,
        [FromQuery] int offset = 0,
        [FromQuery] int limit = 20,
        CancellationToken ct = default)
    {
        var validationError = ArtworkSearchRequestValidator.Validate(query, offset, limit);
        if (validationError is not null)
        {
            var message = validationError switch
            {
                "invalid_query" => "أدخل كلمة بحث من حرفين على الأقل.",
                "query_too_long" => "يجب ألا يتجاوز البحث 100 حرف.",
                "paging_limit_exceeded" => "نطاق البحث لا يمكن أن يتجاوز أول 10,000 نتيجة.",
                _ => "offset يجب ألا يكون سالبًا وlimit يجب أن يكون بين 1 و50."
            };
            return BadRequest(new ApiError(validationError, message));
        }

        try
        {
            var result = await museum.SearchAsync(query!.Trim(), offset, limit, ct);
            return Ok(result);
        }
        catch (HttpRequestException)
        {
            return StatusCode(StatusCodes.Status502BadGateway,
                new ApiError("museum_unavailable", "تعذر الاتصال بمصدر المتحف. تحقق من الإنترنت وحاول مجددًا."));
        }
        catch (TaskCanceledException) when (!ct.IsCancellationRequested)
        {
            return StatusCode(StatusCodes.Status504GatewayTimeout,
                new ApiError("museum_timeout", "انتهت مهلة الاتصال بمصدر المتحف. حاول مجددًا."));
        }
        catch (InvalidDataException)
        {
            return StatusCode(StatusCodes.Status502BadGateway,
                new ApiError("invalid_museum_response", "وصلت استجابة غير صالحة من مصدر المتحف."));
        }
        catch (JsonException)
        {
            return StatusCode(StatusCodes.Status502BadGateway,
                new ApiError("invalid_museum_json", "تعذر قراءة بيانات البحث الواردة من مصدر المتحف."));
        }
    }

    /// <summary>يجلب تفاصيل قطعة واحدة باستخدام معرفها الحقيقي في The Met.</summary>
    [HttpGet("{id:int}")]
    public async Task<IActionResult> Get(int id, CancellationToken ct)
    {
        if (id <= 0)
            return BadRequest(new ApiError("invalid_id", "رقم القطعة يجب أن يكون عددًا موجبًا."));

        try
        {
            var artwork = await museum.GetArtworkAsync(id, ct);
            return artwork is null
                ? NotFound(new ApiError("not_found", "لم يتم العثور على القطعة في مجموعة المتحف."))
                : Ok(artwork);
        }
        catch (HttpRequestException)
        {
            return StatusCode(StatusCodes.Status502BadGateway,
                new ApiError("museum_unavailable", "تعذر الاتصال بمصدر المتحف."));
        }
        catch (TaskCanceledException) when (!ct.IsCancellationRequested)
        {
            return StatusCode(StatusCodes.Status504GatewayTimeout,
                new ApiError("museum_timeout", "انتهت مهلة الاتصال بمصدر المتحف."));
        }
        catch (InvalidDataException)
        {
            return StatusCode(StatusCodes.Status502BadGateway,
                new ApiError("invalid_museum_response", "بيانات القطعة الواردة غير صالحة."));
        }
        catch (JsonException)
        {
            return StatusCode(StatusCodes.Status502BadGateway,
                new ApiError("invalid_museum_json", "تعذر قراءة تفاصيل القطعة الواردة من المتحف."));
        }
    }
}
