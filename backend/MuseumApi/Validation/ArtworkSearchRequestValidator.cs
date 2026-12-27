namespace MuseumApi.Validation;

/// <summary>
/// يتحقق من مدخلات البحث قبل إرسال الطلب إلى The Met API.
/// </summary>
public static class ArtworkSearchRequestValidator
{
    public const int MinimumQueryLength = 2;
    public const int MaximumQueryLength = 100;
    public const int MaximumPageSize = 50;
    public const int MaximumSearchWindow = 10_000;

    public static string? Validate(string? query, int offset, int limit)
    {
        if (string.IsNullOrWhiteSpace(query) || query.Trim().Length < MinimumQueryLength)
            return "invalid_query";

        if (query.Trim().Length > MaximumQueryLength)
            return "query_too_long";

        if (offset < 0 || limit < 1 || limit > MaximumPageSize)
            return "invalid_paging";

        // The Met v1.1 لا يتيح الوصول إلى نتائج بعد نافذة أول 10,000 نتيجة.
        if ((long)offset + limit > MaximumSearchWindow)
            return "paging_limit_exceeded";

        return null;
    }
}
