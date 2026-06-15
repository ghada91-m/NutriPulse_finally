using System.IdentityModel.Tokens.Jwt;
using System.Security.Cryptography;
using System.Security.Claims;
using System.Text;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.IdentityModel.Tokens;
using NutriPulse.Common;
using NutriPulse.Constants;
using NutriPulse.Models;
using NutriPulse.Repositories;
using NutriPulse.Services;
using AuthenticationResponse = NutriPulse.Contracts.Authentication.AuthenticationResponse;
using ForgotPasswordRequest = NutriPulse.Contracts.Authentication.ForgotPasswordRequest;
using LoginRequest = NutriPulse.Contracts.Authentication.LoginRequest;
using RegisterRequest = NutriPulse.Contracts.Authentication.RegisterRequest;
using ResetPasswordRequest = NutriPulse.Contracts.Authentication.ResetPasswordRequest;

namespace NutriPulse.Controllers;

/// <summary>
/// Handles user registration, login, and two-step password recovery.
/// All endpoints are publicly accessible — no JWT is required.
/// </summary>
/// <remarks>
/// <b>Token format:</b> HMAC-SHA256 signed JWT, valid for ~208 days (300 000 minutes).<br/>
/// <b>JWT claims included:</b>
/// <list type="bullet">
///   <item><c>sub</c> / <c>nameid</c> — ASP.NET Identity user ID (GUID string)</item>
///   <item><c>jti</c> — unique token ID (Guid)</item>
///   <item><c>unique_name</c> / <c>name</c> — username</item>
///   <item><c>email</c> — email address</item>
///   <item><c>role[]</c> — one entry per assigned role (e.g. "User" or "Admin")</item>
/// </list>
/// <b>Usage after login/register:</b> attach the token to every authenticated request as
/// <c>Authorization: Bearer {token}</c>.
/// </remarks>
[ApiController]
[Route("api/[controller]")]
public sealed class AuthenticationController : NutriPulseController
{
    private const string JwtKey = "THIS_IS_A_DEMO_JWT_SECRET_KEY_CHANGE_ME_1234567890";
    private const string JwtIssuer = "NutriPulse.Api";
    private const string JwtAudience = "NutriPulse.Client";
    private const int JwtExpiryMinutes = 300000;
    private const int PasswordResetCodeLength = 6;
    private const int PasswordResetCodeExpiryMinutes = 10;
    private const string PasswordResetRequestMessage = "If an account with that email exists, the password reset flow has been started.";
    private const string PasswordResetCompletedMessage = "Password has been reset successfully.";
    private const string InvalidPasswordResetCodeMessage = "Invalid or expired reset code.";

    private readonly IEmailService _emailService;
    private readonly IDietaryPlanService _dietaryPlanService;
    private readonly IReminderRepository _reminderRepository;

    public AuthenticationController(
        UserManager<ApplicationUser> userManager,
        IEmailService emailService,
        IDietaryPlanService dietaryPlanService,
        IReminderRepository reminderRepository)
        : base(userManager)
    {
        _emailService = emailService;
        _dietaryPlanService = dietaryPlanService;
        _reminderRepository = reminderRepository;
    }

    /// <summary>Register a new user account.</summary>
    /// <remarks>
    /// <para>
    /// Creates a new <c>ApplicationUser</c>, assigns the <c>User</c> role, then immediately
    /// issues a JWT — the client is authenticated without a separate login call.
    /// </para>
    /// <para>
    /// <b>Business logic:</b>
    /// <list type="number">
    ///   <item>Check email uniqueness → <c>409</c> if taken.</item>
    ///   <item>Check username uniqueness → <c>409</c> if taken.</item>
    ///   <item>Create the user via Identity (password hashed + validated).</item>
    ///   <item>Assign the <c>"User"</c> role.</item>
    ///   <item>Sign and return a JWT with the user's claims and role.</item>
    /// </list>
    /// </para>
    /// <para>
    /// <b>Response shape:</b>
    /// <c>{ token, expiresAtUtc, userName, email, roles[] }</c>
    /// </para>
    /// </remarks>
    /// <param name="request">Username, email, password, and age.</param>
    /// <response code="200">Account created. Returns a JWT token and basic user info.</response>
    /// <response code="400">Password does not satisfy the minimum requirements.</response>
    /// <response code="409">The email address or username is already registered.</response>
    [AllowAnonymous]
    [HttpPost("register")]
    [ProducesResponseType(typeof(AuthenticationResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<AuthenticationResponse>> Register(RegisterRequest request)
    {
        var existingEmailUser = await _userManager.FindByEmailAsync(request.Email);
        if (existingEmailUser is not null)
        {
            return Conflict(new { Message = "Email is already registered." });
        }

        var existingUserNameUser = await _userManager.FindByNameAsync(request.UserName);
        if (existingUserNameUser is not null)
        {
            return Conflict(new { Message = "Username is already taken." });
        }

        var user = new ApplicationUser
        {
            UserName = request.UserName,
            Email = request.Email,
            Age = request.Age,
            Gender = request.Gender,
            WeightKg = request.WeightKg,
            HeightCm = request.HeightCm,
            Goal = request.Goal
        };

        var createResult = await _userManager.CreateAsync(user, request.Password);
        if (!createResult.Succeeded)
        {
            return BadRequest(new
            {
                Errors = createResult.Errors.Select(error => error.Description)
            });
        }

        var assignRoleResult = await _userManager.AddToRoleAsync(user, AppRoles.User);
        if (!assignRoleResult.Succeeded)
        {
            return BadRequest(new
            {
                Errors = assignRoleResult.Errors.Select(error => error.Description)
            });
        }

        var bmr = NutritionCalculator.CalculateBmr(user);
        var (suggestedCalories, _) = NutritionCalculator.GetCalorieGoal(bmr, user.Goal);
        await _dietaryPlanService.AssignPlanAsync(user, suggestedCalories);
        await _reminderRepository.SeedDefaultRemindersAsync(user.Id);

        var registerRoles = await _userManager.GetRolesAsync(user);
        var (registerToken, registerExpiresAtUtc) = CreateJwtToken(user, registerRoles);

        return Ok(new AuthenticationResponse
        {
            Token = registerToken,
            ExpiresAtUtc = registerExpiresAtUtc,
            UserName = user.UserName ?? string.Empty,
            Email = user.Email ?? string.Empty,
            Roles = registerRoles
        });
    }

    /// <summary>Sign in to an existing account.</summary>
    /// <remarks>
    /// <para>
    /// Accepts either an email address or a username together with the account password.
    /// At least one of <c>Email</c> or <c>UserName</c> must be supplied.
    /// </para>
    /// <para>
    /// <b>Business logic:</b>
    /// <list type="number">
    ///   <item>Resolve the user by email (preferred) or username.</item>
    ///   <item>Validate password via Identity's password hasher.</item>
    ///   <item>Sign and return a JWT with the user's claims and roles.</item>
    /// </list>
    /// The error message is deliberately identical for "user not found" and "wrong password"
    /// to avoid leaking whether an email is registered.
    /// </para>
    /// <para>
    /// <b>Response shape:</b>
    /// <c>{ token, expiresAtUtc, userName, email, roles[] }</c>
    /// </para>
    /// </remarks>
    /// <param name="request">Login credentials — email or username, plus the password.</param>
    /// <response code="200">Login successful. Returns a JWT token and basic user info.</response>
    /// <response code="400">Neither email nor username was provided.</response>
    /// <response code="401">The credentials are incorrect or the account does not exist.</response>
    [AllowAnonymous]
    [HttpPost("login")]
    [ProducesResponseType(typeof(AuthenticationResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<AuthenticationResponse>> Login(LoginRequest request)
    {
        if (string.IsNullOrWhiteSpace(request.Email) && string.IsNullOrWhiteSpace(request.UserName))
        {
            return BadRequest(new { Message = "Email or username is required." });
        }

        ApplicationUser? user;
        if (!string.IsNullOrWhiteSpace(request.Email))
        {
            user = await _userManager.FindByEmailAsync(request.Email);
        }
        else
        {
            user = await _userManager.FindByNameAsync(request.UserName!);
        }

        if (user is null)
        {
            return Unauthorized(new { Message = "Invalid username/email or password." });
        }

        var validPassword = await _userManager.CheckPasswordAsync(user, request.Password);
        if (!validPassword)
        {
            return Unauthorized(new { Message = "Invalid username/email or password." });
        }

        var loginRoles = await _userManager.GetRolesAsync(user);
        var (loginToken, loginExpiresAtUtc) = CreateJwtToken(user, loginRoles);

        return Ok(new AuthenticationResponse
        {
            Token = loginToken,
            ExpiresAtUtc = loginExpiresAtUtc,
            UserName = user.UserName ?? string.Empty,
            Email = user.Email ?? string.Empty,
            Roles = loginRoles
        });
    }

    /// <summary>Request a password reset code by email.</summary>
    /// <remarks>
    /// <para>
    /// Generates a 6-digit numeric verification code, stores it on the user record
    /// with a 10-minute expiry, and emails it to the provided address.
    /// </para>
    /// <para>
    /// <b>Business logic:</b>
    /// <list type="number">
    ///   <item>Look up the user by email.</item>
    ///   <item>If the user exists, generate a random 6-digit code via
    ///     <c>RandomNumberGenerator</c> and persist it with <c>ExpiresAtUtc = now + 10 min</c>.</item>
    ///   <item>Send the code by email via <c>IEmailService</c>.</item>
    /// </list>
    /// The response is identical whether or not the email is registered
    /// (prevents user-enumeration attacks).
    /// </para>
    /// <para>Pass the received code to <c>POST /api/authentication/reset-password</c> to complete the reset.</para>
    /// </remarks>
    /// <param name="request">The email address associated with the account.</param>
    /// <response code="200">
    /// The request was processed. A reset code has been sent if the email is registered.
    /// </response>
    [AllowAnonymous]
    [HttpPost("forgot-password")]
    [ProducesResponseType(StatusCodes.Status200OK)]
    public async Task<ActionResult> ForgotPassword(ForgotPasswordRequest request)
    {
        var user = await _userManager.FindByEmailAsync(request.Email);
        if (user is null)
        {
            return Ok(new { Message = PasswordResetRequestMessage });
        }

        var resetCode = GenerateNumericCode(PasswordResetCodeLength);
        user.PasswordResetCode = resetCode;
        user.PasswordResetCodeExpiresAtUtc = DateTime.UtcNow.AddMinutes(PasswordResetCodeExpiryMinutes);

        var updateUserResult = await _userManager.UpdateAsync(user);
        if (!updateUserResult.Succeeded)
        {
            return BadRequest(new
            {
                Errors = updateUserResult.Errors.Select(error => error.Description)
            });
        }

        await _emailService.SendPasswordResetCodeAsync(
            user.Email!,
            resetCode,
            PasswordResetCodeExpiryMinutes,
            HttpContext.RequestAborted);

        return Ok(new { Message = PasswordResetRequestMessage });
    }

    /// <summary>Reset the account password using a verification code.</summary>
    /// <remarks>
    /// <para>
    /// Completes the two-step password-reset flow started by
    /// <c>POST /api/authentication/forgot-password</c>.
    /// </para>
    /// <para>
    /// <b>Business logic:</b>
    /// <list type="number">
    ///   <item>Look up the user by email — <c>400</c> if not found (same message as invalid code).</item>
    ///   <item>Verify the code is not expired (<c>ExpiresAtUtc &gt; now</c>) and matches exactly.</item>
    ///   <item>Call Identity's <c>ResetPasswordAsync</c> with a freshly generated reset token.</item>
    ///   <item>Clear <c>PasswordResetCode</c> and <c>PasswordResetCodeExpiresAtUtc</c> so the
    ///     code is single-use — the user must call <c>forgot-password</c> again to get a new one.</item>
    /// </list>
    /// </para>
    /// </remarks>
    /// <param name="request">Email, the 6-digit reset code, and the desired new password.</param>
    /// <response code="200">Password was reset successfully.</response>
    /// <response code="400">
    /// The reset code is invalid, expired, or the new password does not meet requirements.
    /// </response>
    [AllowAnonymous]
    [HttpPost("reset-password")]
    [ProducesResponseType(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    public async Task<ActionResult> ResetPassword(ResetPasswordRequest request)
    {
        var user = await _userManager.FindByEmailAsync(request.Email);
        if (user is null)
        {
            return BadRequest(new { Message = InvalidPasswordResetCodeMessage });
        }

        var isCodeExpired = user.PasswordResetCodeExpiresAtUtc is null || user.PasswordResetCodeExpiresAtUtc <= DateTime.UtcNow;
        var isCodeInvalid = string.IsNullOrWhiteSpace(user.PasswordResetCode) ||
                            !string.Equals(user.PasswordResetCode, request.Code.Trim(), StringComparison.Ordinal);

        if (isCodeExpired || isCodeInvalid)
        {
            return BadRequest(new { Message = InvalidPasswordResetCodeMessage });
        }

        var passwordResetToken = await _userManager.GeneratePasswordResetTokenAsync(user);

        var resetResult = await _userManager.ResetPasswordAsync(
            user,
            passwordResetToken,
            request.NewPassword);

        if (!resetResult.Succeeded)
        {
            return BadRequest(new
            {
                Errors = resetResult.Errors.Select(error => error.Description)
            });
        }

        user.PasswordResetCode = null;
        user.PasswordResetCodeExpiresAtUtc = null;

        var clearCodeResult = await _userManager.UpdateAsync(user);
        if (!clearCodeResult.Succeeded)
        {
            return BadRequest(new
            {
                Errors = clearCodeResult.Errors.Select(error => error.Description)
            });
        }

        return Ok(new { Message = PasswordResetCompletedMessage });
    }

    private static string GenerateNumericCode(int length)
    {
        var codeChars = new char[length];

        for (var index = 0; index < length; index++)
        {
            codeChars[index] = (char)('0' + RandomNumberGenerator.GetInt32(0, 10));
        }

        return new string(codeChars);
    }

    private static (string Token, DateTime ExpiresAtUtc) CreateJwtToken(ApplicationUser user, IEnumerable<string> roles)
    {
        var expiresAtUtc = DateTime.UtcNow.AddMinutes(JwtExpiryMinutes);

        var claims = new List<Claim>
        {
            new(JwtRegisteredClaimNames.Sub, user.Id),
            new(JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString()),
            new(JwtRegisteredClaimNames.UniqueName, user.UserName ?? string.Empty),
            new(JwtRegisteredClaimNames.Email, user.Email ?? string.Empty),
            new(ClaimTypes.NameIdentifier, user.Id),
            new(ClaimTypes.Name, user.UserName ?? string.Empty)
        };

        claims.AddRange(roles.Select(role => new Claim(ClaimTypes.Role, role)));

        var signingCredentials = new SigningCredentials(
            new SymmetricSecurityKey(Encoding.UTF8.GetBytes(JwtKey)),
            SecurityAlgorithms.HmacSha256);

        var token = new JwtSecurityToken(
            issuer: JwtIssuer,
            audience: JwtAudience,
            claims: claims,
            expires: expiresAtUtc,
            signingCredentials: signingCredentials);

        return (new JwtSecurityTokenHandler().WriteToken(token), expiresAtUtc);
    }
}
