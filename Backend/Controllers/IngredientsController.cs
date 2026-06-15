using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using NutriPulse.Data;
using NutriPulse.Models;

namespace NutriPulse.Controllers;

/// <summary>
/// Provides read-only access to the ingredient database used when logging meals.
/// All endpoints require a valid JWT (<c>Authorization: Bearer {token}</c>).
/// </summary>
/// <remarks>
/// <para>
/// This controller is purely a reference catalogue — no data is written here.
/// Clients use it in two ways:
/// <list type="bullet">
///   <item><b>Search flow:</b> call <c>GET /api/ingredients?q=</c> to let the user
///     pick an ingredient by name, then pass the returned <c>id</c> in the
///     <c>POST /api/meals</c> body as <c>ingredientId</c>.</item>
///   <item><b>Barcode flow:</b> call <c>GET /api/ingredients/barcode/{barcode}</c>
///     after scanning a product; if found, the client can pre-fill the meal form
///     with the product's nutrition data.</item>
/// </list>
/// </para>
/// <para>
/// <b>Nutrition values:</b> <c>proteinPer100g</c> and <c>carbsPer100g</c> are the
/// exact values the server uses when computing meal macros:
/// <c>nutrientPer100g × quantityGrams / 100</c>. Expose them in the UI so users
/// can preview nutrition before submitting.
/// </para>
/// </remarks>
[Authorize]
[ApiController]
[Route("api/[controller]")]
public sealed class IngredientsController : NutriPulseController
{
    private readonly ApplicationDbContext _db;

    public IngredientsController(ApplicationDbContext db, UserManager<ApplicationUser> userManager)
        : base(userManager)
    {
        _db = db;
    }

    /// <summary>Look up a product by its barcode string.</summary>
    /// <remarks>
    /// <para>
    /// Performs an exact-match lookup against the <c>Barcode</c> column
    /// (e.g. <c>PRD-1001</c>). The barcode value is case-sensitive.
    /// </para>
    /// <para>
    /// <b>Response shape:</b>
    /// <code>
    /// { id, name, barcode, proteinPer100g, carbsPer100g }
    /// </code>
    /// Use the returned <c>id</c> in <c>POST /api/meals</c> to log this product as
    /// a meal ingredient with a chosen quantity.
    /// </para>
    /// </remarks>
    /// <param name="barcode">The exact barcode value (e.g. <c>PRD-1001</c>).</param>
    /// <response code="200">Returns the matching product with nutritional values per 100 g.</response>
    /// <response code="401">The request is missing or has an invalid JWT token.</response>
    /// <response code="404">No product with the given barcode exists in the database.</response>
    [HttpGet("barcode/{barcode}")]
    [ProducesResponseType(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult> GetByBarcode(string barcode)
    {
        var ingredient = await _db.Ingredients
            .Where(i => i.Barcode == barcode)
            .Select(i => new
            {
                i.Id,
                i.Name,
                i.Barcode,
                i.ProteinPer100g,
                i.CarbsPer100g,
            })
            .FirstOrDefaultAsync();

        if (ingredient is null)
            return NotFound(new { message = "Product not found" });

        return Ok(ingredient);
    }

    /// <summary>List or search available ingredients.</summary>
    /// <remarks>
    /// <para>
    /// Returns all ingredients ordered alphabetically by name.
    /// Supply the optional <c>q</c> parameter to filter results to ingredients
    /// whose name contains the search term (case-insensitive on most databases).
    /// </para>
    /// <para>
    /// <b>Response shape:</b>
    /// <code>
    /// [
    ///   { id, name, proteinPer100g, carbsPer100g }
    /// ]
    /// </code>
    /// </para>
    /// <para>
    /// Use the <c>id</c> values when composing the <c>POST /api/meals</c> request body.
    /// The <c>proteinPer100g</c> and <c>carbsPer100g</c> values are the same figures
    /// the server uses to compute nutrition — display them so the user can preview
    /// macros before logging a meal.
    /// </para>
    /// </remarks>
    /// <param name="q">Optional name filter — returns ingredients whose name contains this string.</param>
    /// <response code="200">Returns a list of matching ingredients with their nutritional values per 100 g.</response>
    /// <response code="401">The request is missing or has an invalid JWT token.</response>
    [HttpGet]
    [ProducesResponseType(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult> GetIngredients([FromQuery] string? q)
    {
        var query = _db.Ingredients.AsQueryable();

        if (!string.IsNullOrWhiteSpace(q))
        {
            query = query.Where(i => i.Name.Contains(q));
        }

        var ingredients = await query
            .OrderBy(i => i.Name)
            .Select(i => new
            {
                i.Id,
                i.Name,
                i.ProteinPer100g,
                i.CarbsPer100g
            })
            .ToListAsync();

        return Ok(ingredients);
    }
}
