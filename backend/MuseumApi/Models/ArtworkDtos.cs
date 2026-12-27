namespace MuseumApi.Models;

// نموذج مختصر وثابت للقطعة الفنية كما يحتاجه تطبيق Flutter.
public sealed record ArtworkDto(
    int ObjectId,
    string? Title,
    string? Artist,
    string? Culture,
    string? Period,
    string? Date,
    string? Medium,
    string? Department,
    string? ImageSmall,
    string? Image,
    bool IsPublicDomain,
    string? ObjectUrl);

public sealed record ArtworkSearchResult(int Total, IReadOnlyList<int> ObjectIds);
public sealed record DepartmentDto(int DepartmentId, string DisplayName);
public sealed record ApiError(string Code, string Message);
