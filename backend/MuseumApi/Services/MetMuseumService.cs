using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using MuseumApi.Models;

namespace MuseumApi.Services;

// مسؤول عن الاتصال بمصدر The Met وتحويل JSON إلى نماذج واضحة.
public sealed class MetMuseumService(HttpClient http)
{
    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web);

    public async Task<ArtworkSearchResult> SearchAsync(string query, int offset, int limit, CancellationToken ct)
    {
        var url = $"public/collection/v1.1/search?q={Uri.EscapeDataString(query)}&hasImages=true&offset={offset}&limit={limit}";
        using var response = await http.GetAsync(url, ct);
        response.EnsureSuccessStatusCode();
        var data = await response.Content.ReadFromJsonAsync<SearchResponse>(JsonOptions, ct)
                   ?? throw new InvalidDataException("استجابة البحث فارغة أو غير صالحة.");
        return new ArtworkSearchResult(data.Total, data.ObjectIds ?? []);
    }

    public async Task<ArtworkDto?> GetArtworkAsync(int id, CancellationToken ct)
    {
        using var response = await http.GetAsync($"public/collection/v1/objects/{id}", ct);
        if (response.StatusCode == HttpStatusCode.NotFound) return null;
        response.EnsureSuccessStatusCode();
        var item = await response.Content.ReadFromJsonAsync<MetObject>(JsonOptions, ct)
                   ?? throw new InvalidDataException("بيانات القطعة غير صالحة.");
        return new ArtworkDto(item.ObjectId, item.Title, item.ArtistDisplayName, item.Culture,
            item.Period, item.ObjectDate, item.Medium, item.Department,
            item.PrimaryImageSmall, item.PrimaryImage, item.IsPublicDomain,
            item.ObjectUrl);
    }

    public async Task<IReadOnlyList<DepartmentDto>> GetDepartmentsAsync(CancellationToken ct)
    {
        var data = await http.GetFromJsonAsync<DepartmentsResponse>("public/collection/v1/departments", JsonOptions, ct)
                   ?? throw new InvalidDataException("تعذر قراءة أقسام المتحف.");
        return data.Departments.Select(d => new DepartmentDto(d.DepartmentId, d.DisplayName)).ToList();
    }

    private sealed record SearchResponse(int Total, int[]? ObjectIds);
    private sealed record DepartmentsResponse(List<DepartmentItem> Departments);
    private sealed record DepartmentItem(int DepartmentId, string DisplayName);

    // الحقول تطابق أسماء JSON الفعلية في سجل The Met.
    private sealed record MetObject(int ObjectId, string? Title, string? ArtistDisplayName,
        string? Culture, string? Period, string? ObjectDate, string? Medium,
        string? Department, string? PrimaryImageSmall, string? PrimaryImage,
        bool IsPublicDomain, string? ObjectUrl);
}
