using Xunit;
using MuseumApi.Validation;

namespace MuseumApi.Tests;

public sealed class ArtworkSearchRequestValidatorTests
{
    [Theory]
    [InlineData("sunflowers", 0, 20)]
    [InlineData("art", 100, 50)]
    [InlineData("ceramics", 9_950, 50)]
    public void Validate_ValidRequest_ReturnsNoError(string query, int offset, int limit)
    {
        Assert.Null(ArtworkSearchRequestValidator.Validate(query, offset, limit));
    }

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData(" ")]
    [InlineData("a")]
    public void Validate_MissingOrShortQuery_ReturnsInvalidQuery(string? query)
    {
        Assert.Equal("invalid_query", ArtworkSearchRequestValidator.Validate(query, 0, 20));
    }

    [Fact]
    public void Validate_QueryLongerThan100Characters_ReturnsQueryTooLong()
    {
        Assert.Equal("query_too_long", ArtworkSearchRequestValidator.Validate(new string('x', 101), 0, 20));
    }

    [Theory]
    [InlineData(-1, 20)]
    [InlineData(0, 0)]
    [InlineData(0, 51)]
    public void Validate_InvalidPageValues_ReturnsInvalidPaging(int offset, int limit)
    {
        Assert.Equal("invalid_paging", ArtworkSearchRequestValidator.Validate("painting", offset, limit));
    }

    [Theory]
    [InlineData(9_981, 20)]
    [InlineData(10_000, 1)]
    public void Validate_WindowBeyond10000_ReturnsPagingLimitExceeded(int offset, int limit)
    {
        Assert.Equal("paging_limit_exceeded", ArtworkSearchRequestValidator.Validate("painting", offset, limit));
    }
}
