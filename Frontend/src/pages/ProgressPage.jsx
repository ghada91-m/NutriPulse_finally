import { useEffect, useState } from 'react';
import {
  Alert,
  Box,
  ButtonGroup,
  Button,
  Chip,
  CircularProgress,
  Container,
  LinearProgress,
  Paper,
  Skeleton,
  Typography,
} from '@mui/material';
import Grid from '@mui/material/Grid';
import {
  Bedtime,
  BoltOutlined,
  EmojiEvents,
  FavoriteRounded,
  LocalFireDepartment,
  MonitorWeight,
  Restaurant,
  WaterDrop,
} from '@mui/icons-material';
import AppNavbar from '../components/AppNavbar';
import { useAuth } from '../contexts/AuthContext';
import {
  getHealthScore,
  getHealthStatus,
  getGoalProgress,
  getNutrition,
  getHydration,
  getActivity,
  getSleep,
  getWeeklySummary,
} from '../api/progressApi';

// ─── helpers ─────────────────────────────────────────────────────────────────

function scoreColor(score) {
  if (score >= 80) return '#2e7d32';
  if (score >= 60) return '#1976d2';
  return '#ed6c02';
}

function bmiColor(cls) {
  if (cls === 'Healthy') return 'success';
  if (cls === 'Underweight') return 'warning';
  if (cls === 'Overweight') return 'warning';
  return 'error';
}

function progressBarColor(pct) {
  if (pct >= 80) return '#2e7d32';
  if (pct >= 50) return '#1976d2';
  return '#ed6c02';
}

function SectionLabel({ children }) {
  return (
    <Typography
      variant="subtitle2"
      fontWeight={700}
      color="text.secondary"
      sx={{ textTransform: 'uppercase', letterSpacing: 0.8, fontSize: 11, mb: 1.5 }}
    >
      {children}
    </Typography>
  );
}

function CardSkeleton({ height = 180 }) {
  return (
    <Paper elevation={0} sx={{ p: 3, borderRadius: 3, border: '1px solid', borderColor: 'divider', height }}>
      <Skeleton width="50%" height={20} sx={{ mb: 1 }} />
      <Skeleton width="30%" height={48} sx={{ mb: 1 }} />
      <Skeleton width="100%" height={8} sx={{ borderRadius: 1, mb: 1 }} />
      <Skeleton width="60%" height={16} />
    </Paper>
  );
}

function ProgressBar({ value, color, height = 8 }) {
  return (
    <LinearProgress
      variant="determinate"
      value={Math.min(value, 100)}
      sx={{
        height,
        borderRadius: height,
        bgcolor: 'grey.100',
        '& .MuiLinearProgress-bar': { bgcolor: color ?? '#2e7d32', borderRadius: height },
      }}
    />
  );
}

// ─── sub-cards ───────────────────────────────────────────────────────────────

function HealthScoreCard({ data }) {
  const color = scoreColor(data.score);
  const components = [
    { label: 'BMI', value: data.bmiScore },
    { label: 'Calories', value: data.calorieScore },
    { label: 'Hydration', value: data.hydrationScore },
    { label: 'Activity', value: data.activityScore },
    { label: 'Sleep', value: data.sleepScore },
  ];

  return (
    <Paper elevation={0} sx={{ p: 3, borderRadius: 3, border: '1px solid', borderColor: 'divider', height: '100%' }}>
      <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 2.5 }}>
        <FavoriteRounded sx={{ color: 'error.main', fontSize: 20 }} />
        <Typography variant="subtitle1" fontWeight={700}>Health Score</Typography>
      </Box>

      <Box sx={{ display: 'flex', gap: 3, alignItems: 'center', flexWrap: 'wrap' }}>
        {/* Circular score */}
        <Box sx={{ position: 'relative', display: 'inline-flex', flexShrink: 0 }}>
          <CircularProgress
            variant="determinate"
            value={100}
            size={110}
            thickness={5}
            sx={{ color: 'grey.200', position: 'absolute', top: 0, left: 0 }}
          />
          <CircularProgress
            variant="determinate"
            value={data.score}
            size={110}
            thickness={5}
            sx={{ color }}
          />
          <Box sx={{
            position: 'absolute', top: 0, left: 0, bottom: 0, right: 0,
            display: 'flex', alignItems: 'center', justifyContent: 'center', flexDirection: 'column',
          }}>
            <Typography variant="h4" fontWeight={800} sx={{ lineHeight: 1, color }}>
              {data.score}
            </Typography>
            <Typography variant="caption" color="text.secondary" fontWeight={600}>/ 100</Typography>
          </Box>
        </Box>

        {/* Component breakdown */}
        <Box sx={{ flex: 1, minWidth: 160 }}>
          <Chip
            label={data.status}
            size="small"
            sx={{ mb: 1.5, fontWeight: 700, bgcolor: color, color: '#fff', fontSize: 12 }}
          />
          <Box sx={{ display: 'flex', flexDirection: 'column', gap: 0.8 }}>
            {components.map((c) => (
              <Box key={c.label} sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                <Typography variant="caption" color="text.secondary" sx={{ width: 60, flexShrink: 0 }}>
                  {c.label}
                </Typography>
                <Box sx={{ flex: 1 }}>
                  <ProgressBar value={(c.value / 20) * 100} color={color} height={5} />
                </Box>
                <Typography variant="caption" fontWeight={700} sx={{ width: 24, textAlign: 'right', color }}>
                  {c.value}
                </Typography>
              </Box>
            ))}
          </Box>
        </Box>
      </Box>
    </Paper>
  );
}

function HealthStatusCard({ data }) {
  const color = data.classification ? bmiColor(data.classification) : 'default';

  return (
    <Paper elevation={0} sx={{ p: 3, borderRadius: 3, border: '1px solid', borderColor: 'divider', height: '100%' }}>
      <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 2.5 }}>
        <MonitorWeight sx={{ color: 'primary.main', fontSize: 20 }} />
        <Typography variant="subtitle1" fontWeight={700}>BMI Status</Typography>
      </Box>

      {data.bmi ? (
        <>
          <Typography variant="h3" fontWeight={800} color={`${color}.main`} sx={{ lineHeight: 1 }}>
            {data.bmi}
          </Typography>
          <Chip
            label={data.classification}
            color={color}
            size="small"
            sx={{ mt: 1, mb: 2, fontWeight: 700 }}
          />
          <Typography variant="body2" color="text.secondary">
            Healthy range: {data.healthyBmiMin} – {data.healthyBmiMax}
          </Typography>

          {/* BMI scale bar */}
          <Box sx={{ mt: 2 }}>
            <Box sx={{ display: 'flex', mb: 0.5 }}>
              {[
                { label: 'Under', color: '#42a5f5', width: '20%' },
                { label: 'Healthy', color: '#2e7d32', width: '30%' },
                { label: 'Over', color: '#ffa726', width: '25%' },
                { label: 'Obese', color: '#f44336', width: '25%' },
              ].map((seg) => (
                <Box
                  key={seg.label}
                  sx={{
                    width: seg.width,
                    height: 8,
                    bgcolor: seg.color,
                    '&:first-of-type': { borderRadius: '4px 0 0 4px' },
                    '&:last-of-type': { borderRadius: '0 4px 4px 0' },
                  }}
                />
              ))}
            </Box>
            <Box sx={{ display: 'flex', justifyContent: 'space-between' }}>
              <Typography variant="caption" color="text.secondary">10</Typography>
              <Typography variant="caption" color="text.secondary">18.5</Typography>
              <Typography variant="caption" color="text.secondary">25</Typography>
              <Typography variant="caption" color="text.secondary">30</Typography>
              <Typography variant="caption" color="text.secondary">40+</Typography>
            </Box>
          </Box>
        </>
      ) : (
        <Typography variant="body2" color="text.secondary">
          Complete your health profile to see your BMI.
        </Typography>
      )}
    </Paper>
  );
}

function GoalProgressCard({ data }) {
  const pct = data.completionPercent ?? 0;
  const color = progressBarColor(pct);

  return (
    <Paper elevation={0} sx={{ p: 3, borderRadius: 3, border: '1px solid', borderColor: 'divider' }}>
      <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 2.5 }}>
        <EmojiEvents sx={{ color: '#f59e0b', fontSize: 20 }} />
        <Typography variant="subtitle1" fontWeight={700}>
          Goal Progress
          {data.goal && (
            <Typography component="span" variant="body2" color="text.secondary" sx={{ ml: 1 }}>
              ({data.goal.replace(/([A-Z])/g, ' $1').trim()})
            </Typography>
          )}
        </Typography>
      </Box>

      {data.currentWeightKg ? (
        <>
          <Grid container spacing={3} sx={{ mb: 2.5 }}>
            {[
              { label: 'Current Weight', value: `${data.currentWeightKg} kg` },
              { label: 'Target Weight', value: data.targetWeightKg ? `${data.targetWeightKg} kg` : '—' },
              { label: 'Remaining', value: data.remainingKg != null ? `${Math.abs(data.remainingKg)} kg` : '—' },
              { label: 'Completion', value: `${pct}%` },
            ].map((item) => (
              <Grid key={item.label} size={{ xs: 6, sm: 3 }}>
                <Typography variant="caption" color="text.secondary" fontWeight={500} display="block">
                  {item.label}
                </Typography>
                <Typography variant="h6" fontWeight={700}>{item.value}</Typography>
              </Grid>
            ))}
          </Grid>

          <Box sx={{ display: 'flex', alignItems: 'center', gap: 1.5 }}>
            <Box sx={{ flex: 1 }}>
              <ProgressBar value={pct} color={color} height={10} />
            </Box>
            <Typography variant="body2" fontWeight={700} sx={{ color, width: 36, textAlign: 'right' }}>
              {pct}%
            </Typography>
          </Box>
        </>
      ) : (
        <Typography variant="body2" color="text.secondary">
          Complete your health profile (weight, height, goal) to track goal progress.
        </Typography>
      )}
    </Paper>
  );
}

function NutritionCard({ data }) {
  const calPct = data.calorieAchievementPercent ?? 0;
  const color = progressBarColor(calPct);

  return (
    <Paper elevation={0} sx={{ p: 3, borderRadius: 3, border: '1px solid', borderColor: 'divider', height: '100%' }}>
      <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 2.5 }}>
        <Restaurant sx={{ color: '#7c3aed', fontSize: 20 }} />
        <Typography variant="subtitle1" fontWeight={700}>Nutrition</Typography>
      </Box>

      <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'baseline', mb: 0.5 }}>
        <Typography variant="h5" fontWeight={800}>{data.avgDailyCalories.toLocaleString()}</Typography>
        <Typography variant="body2" color="text.secondary">/ {data.targetCalories.toLocaleString()} kcal</Typography>
      </Box>
      <Typography variant="caption" color="text.secondary" sx={{ display: 'block', mb: 1 }}>
        avg daily calories · {calPct}% of target
      </Typography>
      <ProgressBar value={calPct} color={color} height={8} />

      <Box sx={{ display: 'flex', gap: 2, mt: 2.5 }}>
        {[
          { label: 'Protein', value: data.avgProteinG, unit: 'g', color: '#7c3aed' },
          { label: 'Carbs', value: data.avgCarbsG, unit: 'g', color: '#0891b2' },
        ].map((m) => (
          <Box key={m.label} sx={{ flex: 1, p: 1.5, borderRadius: 2, bgcolor: 'grey.50', textAlign: 'center' }}>
            <Typography variant="h6" fontWeight={700} sx={{ color: m.color }}>{m.value}{m.unit}</Typography>
            <Typography variant="caption" color="text.secondary">{m.label}</Typography>
          </Box>
        ))}
      </Box>
    </Paper>
  );
}

function HydrationProgressCard({ data }) {
  const pct = data.goalAchievementPercent ?? 0;
  const color = progressBarColor(pct);

  return (
    <Paper elevation={0} sx={{ p: 3, borderRadius: 3, border: '1px solid', borderColor: 'divider', height: '100%' }}>
      <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 2.5 }}>
        <WaterDrop sx={{ color: '#0ea5e9', fontSize: 20 }} />
        <Typography variant="subtitle1" fontWeight={700}>Hydration</Typography>
      </Box>

      <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'baseline', mb: 0.5 }}>
        <Typography variant="h5" fontWeight={800}>{data.avgDailyCups}</Typography>
        <Typography variant="body2" color="text.secondary">/ {data.dailyGoalCups} cups</Typography>
      </Box>
      <Typography variant="caption" color="text.secondary" sx={{ display: 'block', mb: 1 }}>
        avg daily intake · {pct}% of goal
      </Typography>
      <ProgressBar value={pct} color={color} height={8} />

      <Box sx={{ mt: 2.5, display: 'flex', alignItems: 'center', gap: 1 }}>
        <WaterDrop sx={{ color: '#0ea5e9', fontSize: 16 }} />
        <Typography variant="body2" color="text.secondary">
          Goal met on <strong>{data.daysGoalMet}</strong> of {data.days} logged days
        </Typography>
      </Box>
    </Paper>
  );
}

function ActivityProgressCard({ data }) {
  const pct = data.goalAchievementPercent ?? 0;
  const color = progressBarColor(pct);

  return (
    <Paper elevation={0} sx={{ p: 3, borderRadius: 3, border: '1px solid', borderColor: 'divider', height: '100%' }}>
      <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 2.5 }}>
        <BoltOutlined sx={{ color: '#f59e0b', fontSize: 20 }} />
        <Typography variant="subtitle1" fontWeight={700}>Activity</Typography>
      </Box>

      <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'baseline', mb: 0.5 }}>
        <Typography variant="h5" fontWeight={800}>{Number(data.avgDailySteps).toLocaleString()}</Typography>
        <Typography variant="body2" color="text.secondary">/ {data.dailyGoalSteps.toLocaleString()} steps</Typography>
      </Box>
      <Typography variant="caption" color="text.secondary" sx={{ display: 'block', mb: 1 }}>
        avg daily steps · {pct}% of goal
      </Typography>
      <ProgressBar value={pct} color={color} height={8} />

      <Box sx={{ mt: 2.5, display: 'flex', gap: 2 }}>
        <Box sx={{ flex: 1 }}>
          <Typography variant="caption" color="text.secondary">Total Steps</Typography>
          <Typography variant="h6" fontWeight={700}>{data.totalSteps.toLocaleString()}</Typography>
        </Box>
        <Box sx={{ flex: 1 }}>
          <Typography variant="caption" color="text.secondary">Days Goal Met</Typography>
          <Typography variant="h6" fontWeight={700}>{data.daysGoalMet} / {data.days}</Typography>
        </Box>
      </Box>
    </Paper>
  );
}

function SleepCard({ data }) {
  const qualityColor =
    data.qualityScore >= 80 ? '#2e7d32'
    : data.qualityScore >= 60 ? '#1976d2'
    : data.qualityScore >= 40 ? '#ed6c02'
    : '#d32f2f';

  const maxBarH = 52;

  return (
    <Paper elevation={0} sx={{ p: 3, borderRadius: 3, border: '1px solid', borderColor: 'divider', height: '100%' }}>
      <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 2.5 }}>
        <Bedtime sx={{ color: '#6366f1', fontSize: 20 }} />
        <Typography variant="subtitle1" fontWeight={700}>Sleep</Typography>
      </Box>

      <Box sx={{ display: 'flex', gap: 2, alignItems: 'flex-end', mb: 2 }}>
        <Box>
          <Typography variant="h5" fontWeight={800}>{data.avgSleepHours}h</Typography>
          <Typography variant="caption" color="text.secondary">avg per night</Typography>
        </Box>
        <Box sx={{ flex: 1, textAlign: 'right' }}>
          <Typography variant="h6" fontWeight={700} sx={{ color: qualityColor }}>
            {data.qualityScore}/100
          </Typography>
          <Chip
            label={data.qualityLabel}
            size="small"
            sx={{ fontWeight: 700, bgcolor: qualityColor, color: '#fff', fontSize: 11 }}
          />
        </Box>
      </Box>

      {/* Trend bars */}
      {data.trend?.length > 0 && (
        <Box>
          <Typography variant="caption" color="text.secondary" sx={{ display: 'block', mb: 1 }}>
            Daily trend (hours)
          </Typography>
          <Box sx={{ display: 'flex', alignItems: 'flex-end', gap: 0.5, height: maxBarH + 20 }}>
            {data.trend.map((point) => {
              const h = Math.min(point.hours, 12);
              const barH = Math.max((h / 12) * maxBarH, 4);
              const dayLabel = new Date(point.date.toString()).toLocaleDateString('en-US', { weekday: 'short' });
              return (
                <Box key={point.date} sx={{ display: 'flex', flexDirection: 'column', alignItems: 'center', flex: 1, gap: 0.5 }}>
                  <Typography variant="caption" color="text.secondary" sx={{ fontSize: 9, lineHeight: 1 }}>
                    {point.hours > 0 ? `${point.hours}h` : '—'}
                  </Typography>
                  <Box
                    sx={{
                      width: '100%',
                      height: barH,
                      bgcolor: h >= 7 && h <= 9 ? '#2e7d32' : h >= 6 ? '#ed6c02' : '#d32f2f',
                      borderRadius: '3px 3px 0 0',
                    }}
                  />
                  <Typography variant="caption" color="text.secondary" sx={{ fontSize: 9 }}>
                    {dayLabel}
                  </Typography>
                </Box>
              );
            })}
          </Box>
        </Box>
      )}
    </Paper>
  );
}

function WeeklySummaryCard({ data }) {
  const scoreColor2 = scoreColor(data.weeklyScore);
  const stats = [
    { icon: <LocalFireDepartment sx={{ fontSize: 18, color: '#ef4444' }} />, label: 'Meal Streak', value: `${data.mealLoggingStreak} days` },
    { icon: <WaterDrop sx={{ fontSize: 18, color: '#0ea5e9' }} />, label: 'Hydration Days', value: `${data.hydrationGoalDays} / 7` },
    { icon: <Restaurant sx={{ fontSize: 18, color: '#7c3aed' }} />, label: 'Avg Calories', value: `${Number(data.avgDailyCalories).toLocaleString()} kcal` },
    { icon: <BoltOutlined sx={{ fontSize: 18, color: '#f59e0b' }} />, label: 'Avg Steps', value: Number(data.avgDailySteps).toLocaleString() },
    { icon: <Bedtime sx={{ fontSize: 18, color: '#6366f1' }} />, label: 'Avg Sleep', value: `${data.avgSleepHours}h` },
    { icon: <EmojiEvents sx={{ fontSize: 18, color: scoreColor2 }} />, label: 'Weekly Score', value: `${data.weeklyScore}/100` },
  ];

  return (
    <Paper elevation={0} sx={{ p: 3, borderRadius: 3, border: '1px solid', borderColor: 'divider' }}>
      <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 2.5 }}>
        <EmojiEvents sx={{ color: '#f59e0b', fontSize: 20 }} />
        <Typography variant="subtitle1" fontWeight={700}>Weekly Summary</Typography>
      </Box>

      <Grid container spacing={2}>
        {stats.map((s) => (
          <Grid key={s.label} size={{ xs: 6, sm: 4 }}>
            <Box
              sx={{
                p: 1.5,
                borderRadius: 2.5,
                bgcolor: 'grey.50',
                border: '1px solid',
                borderColor: 'divider',
                display: 'flex',
                alignItems: 'center',
                gap: 1,
              }}
            >
              {s.icon}
              <Box>
                <Typography variant="caption" color="text.secondary" sx={{ lineHeight: 1, display: 'block' }}>
                  {s.label}
                </Typography>
                <Typography variant="body2" fontWeight={700}>{s.value}</Typography>
              </Box>
            </Box>
          </Grid>
        ))}
      </Grid>
    </Paper>
  );
}

// ─── main page ───────────────────────────────────────────────────────────────

function extractApiError(reason) {
  if (reason?.response) {
    const status = reason.response.status;
    const url = reason.config?.url ?? '';
    if (status === 404) return `404: Progress endpoints not found on the server (${url}). Redeploy the backend with the latest ProgressController.`;
    if (status === 401) return `401: Token expired or invalid — try logging out and back in.`;
    const msg = reason.response.data?.message ?? reason.response.data?.title ?? reason.response.statusText;
    return `${status}: ${msg} (${url})`;
  }
  return reason?.message ?? 'Network error — check CORS and server availability.';
}

export default function ProgressPage() {
  const { token } = useAuth();
  const [days, setDays] = useState(7);

  // Individual data states so each section loads independently
  const [scoreData, setScoreData]     = useState(null);
  const [statusData, setStatusData]   = useState(null);
  const [goalData, setGoalData]       = useState(null);
  const [weeklyData, setWeeklyData]   = useState(null);
  const [nutritionData, setNutrition] = useState(null);
  const [hydrationData, setHydration] = useState(null);
  const [activityData, setActivity]   = useState(null);
  const [sleepData, setSleep]         = useState(null);

  const [staticLoading, setStaticLoading] = useState(true);
  const [periodLoading, setPeriodLoading] = useState(true);
  const [apiErrors, setApiErrors] = useState([]);

  // Static data — loaded once on mount
  useEffect(() => {
    let cancelled = false;
    async function load() {
      setStaticLoading(true);
      setApiErrors([]);

      const results = await Promise.allSettled([
        getHealthScore(token),
        getHealthStatus(token),
        getGoalProgress(token),
        getWeeklySummary(token),
      ]);

      if (cancelled) return;

      const [scoreRes, statusRes, goalRes, weeklyRes] = results;
      if (scoreRes.status  === 'fulfilled') setScoreData(scoreRes.value.data);
      if (statusRes.status === 'fulfilled') setStatusData(statusRes.value.data);
      if (goalRes.status   === 'fulfilled') setGoalData(goalRes.value.data);
      if (weeklyRes.status === 'fulfilled') setWeeklyData(weeklyRes.value.data);

      const failed = results.filter(r => r.status === 'rejected');
      if (failed.length > 0) {
        // Deduplicate — one 404 message is enough even if all 5 endpoints are missing
        const msgs = [...new Set(failed.map(r => extractApiError(r.reason)))];
        setApiErrors(msgs);
      }

      setStaticLoading(false);
    }
    load();
    return () => { cancelled = true; };
  }, [token]);

  // Period-dependent analytics — reloads when days changes
  useEffect(() => {
    let cancelled = false;
    async function load() {
      setPeriodLoading(true);

      const results = await Promise.allSettled([
        getNutrition(token, days),
        getHydration(token, days),
        getActivity(token, days),
        getSleep(token, days),
      ]);

      if (cancelled) return;

      const [nutRes, hydRes, actRes, slpRes] = results;
      if (nutRes.status === 'fulfilled') setNutrition(nutRes.value.data);
      if (hydRes.status === 'fulfilled') setHydration(hydRes.value.data);
      if (actRes.status === 'fulfilled') setActivity(actRes.value.data);
      if (slpRes.status === 'fulfilled') setSleep(slpRes.value.data);

      const failed = results.filter(r => r.status === 'rejected');
      if (failed.length > 0) {
        const msgs = [...new Set(failed.map(r => extractApiError(r.reason)))];
        setApiErrors(prev => [...new Set([...prev, ...msgs])]);
      }

      setPeriodLoading(false);
    }
    load();
    return () => { cancelled = true; };
  }, [token, days]);

  const PERIOD_OPTIONS = [
    { label: '7 Days', value: 7 },
    { label: '30 Days', value: 30 },
    { label: '90 Days', value: 90 },
  ];

  return (
    <Box sx={{ minHeight: '100vh', bgcolor: 'background.default' }}>
      <AppNavbar />

      <Container maxWidth="lg" sx={{ py: 4 }}>
        {/* Page header */}
        <Box sx={{ display: 'flex', alignItems: 'flex-start', justifyContent: 'space-between', mb: 4, flexWrap: 'wrap', gap: 2 }}>
          <Box>
            <Typography variant="h5" fontWeight={700} color="text.primary">
              Health Progress
            </Typography>
            <Typography variant="body2" color="text.secondary" sx={{ mt: 0.5 }}>
              Long-term trends and personalised insights
            </Typography>
          </Box>
        </Box>

        {/* API error details — shown per unique error */}
        {apiErrors.map((msg, i) => (
          <Alert
            key={i}
            severity="error"
            sx={{ borderRadius: 2, mb: 1.5, fontSize: 13 }}
            onClose={() => setApiErrors(prev => prev.filter((_, j) => j !== i))}
          >
            {msg}
          </Alert>
        ))}

        {/* ── Row 1: Health Score + BMI ── */}
        <SectionLabel>Overview</SectionLabel>
        <Grid container spacing={2} sx={{ mb: 3 }}>
          <Grid size={{ xs: 12, md: 7 }}>
            {staticLoading ? <CardSkeleton height={220} /> : scoreData && <HealthScoreCard data={scoreData} />}
          </Grid>
          <Grid size={{ xs: 12, md: 5 }}>
            {staticLoading ? <CardSkeleton height={220} /> : statusData && <HealthStatusCard data={statusData} />}
          </Grid>
        </Grid>

        {/* ── Row 2: Goal Progress ── */}
        {staticLoading ? (
          <CardSkeleton height={140} />
        ) : goalData && (
          <GoalProgressCard data={goalData} />
        )}

        {/* ── Period selector ── */}
        <Box sx={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', mt: 4, mb: 2 }}>
          <SectionLabel>Analytics</SectionLabel>
          <ButtonGroup size="small" variant="outlined">
            {PERIOD_OPTIONS.map((opt) => (
              <Button
                key={opt.value}
                variant={days === opt.value ? 'contained' : 'outlined'}
                onClick={() => setDays(opt.value)}
                sx={{ fontWeight: 600, minWidth: 70 }}
              >
                {opt.label}
              </Button>
            ))}
          </ButtonGroup>
        </Box>

        {/* ── Row 3: Nutrition + Hydration ── */}
        <Grid container spacing={2} sx={{ mb: 2 }}>
          <Grid size={{ xs: 12, md: 6 }}>
            {periodLoading ? <CardSkeleton height={200} /> : nutritionData && <NutritionCard data={nutritionData} />}
          </Grid>
          <Grid size={{ xs: 12, md: 6 }}>
            {periodLoading ? <CardSkeleton height={200} /> : hydrationData && <HydrationProgressCard data={hydrationData} />}
          </Grid>
        </Grid>

        {/* ── Row 4: Activity + Sleep ── */}
        <Grid container spacing={2} sx={{ mb: 3 }}>
          <Grid size={{ xs: 12, md: 6 }}>
            {periodLoading ? <CardSkeleton height={200} /> : activityData && <ActivityProgressCard data={activityData} />}
          </Grid>
          <Grid size={{ xs: 12, md: 6 }}>
            {periodLoading ? <CardSkeleton height={200} /> : sleepData && <SleepCard data={sleepData} />}
          </Grid>
        </Grid>

        {/* ── Weekly Summary ── */}
        <SectionLabel>This Week</SectionLabel>
        {staticLoading ? (
          <CardSkeleton height={160} />
        ) : weeklyData && (
          <WeeklySummaryCard data={weeklyData} />
        )}

      </Container>
    </Box>
  );
}
