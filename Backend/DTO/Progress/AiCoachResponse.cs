namespace NutriPulse.Contracts.Progress;

public sealed class AiCoachResponse
{
    public IReadOnlyList<string> Recommendations { get; init; } = [];
}
