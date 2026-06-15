import { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  Box, Button, Card, CardContent, Chip, CircularProgress, Container,
  Grid, Tab, Tabs, Typography, useMediaQuery, useTheme,
} from '@mui/material';
import { RestaurantMenu } from '@mui/icons-material';
import AppNavbar from '../components/AppNavbar';
import { useAuth } from '../contexts/AuthContext';
import { getMyPlan } from '../api/dietaryPlansApi';
import { extractErrorMessage } from '../utils/apiError';

const DAYS = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

const GOAL_CONFIG = {
  WeightLoss: { label: 'Weight Loss', color: 'warning' },
  Maintenance: { label: 'Maintenance', color: 'info' },
  WeightGain: { label: 'Weight Gain', color: 'success' },
};

function getDefaultDayIndex() {
  const jsDay = new Date().getDay(); // 0=Sun, 6=Sat
  if (jsDay === 0 || jsDay === 6) return 0;
  return jsDay - 1; // Mon=0 ... Fri=4
}

function formatDate(iso) {
  if (!iso || iso.startsWith('0001')) return '';
  return new Date(iso).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' });
}

export default function MyPlanPage() {
  const navigate = useNavigate();
  const { token } = useAuth();
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('sm'));

  const [plan, setPlan] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [noPlan, setNoPlan] = useState(false);
  const [dayIndex, setDayIndex] = useState(getDefaultDayIndex);

  useEffect(() => {
    let cancelled = false;
    (async () => {
      try {
        const { data } = await getMyPlan(token);
        if (!cancelled) setPlan(data);
      } catch (err) {
        if (cancelled) return;
        if (err.response?.status === 404) setNoPlan(true);
        else setError(extractErrorMessage(err));
      } finally {
        if (!cancelled) setLoading(false);
      }
    })();
    return () => { cancelled = true; };
  }, [token]);

  if (loading) {
    return (
      <>
        <AppNavbar />
        <Box sx={{ display: 'flex', justifyContent: 'center', pt: 10 }}>
          <CircularProgress />
        </Box>
      </>
    );
  }

  if (noPlan) {
    return (
      <>
        <AppNavbar />
        <Container maxWidth="sm" sx={{ pt: 10, textAlign: 'center' }}>
          <RestaurantMenu sx={{ fontSize: 64, color: 'text.disabled', mb: 2 }} />
          <Typography variant="h6" gutterBottom>No plan assigned yet</Typography>
          <Typography color="text.secondary" sx={{ mb: 3 }}>
            Complete your profile to get a personalised dietary plan.
          </Typography>
          <Button variant="contained" onClick={() => navigate('/profile')}>
            Complete Profile
          </Button>
        </Container>
      </>
    );
  }

  if (error) {
    return (
      <>
        <AppNavbar />
        <Container maxWidth="sm" sx={{ pt: 10, textAlign: 'center' }}>
          <Typography color="error">{error}</Typography>
        </Container>
      </>
    );
  }

  const goalCfg = GOAL_CONFIG[plan.goal] ?? { label: plan.goal, color: 'default' };
  const assignedLabel = formatDate(plan.assignedAt);
  const dayData = plan.weeklySchedule?.[dayIndex];

  return (
    <>
      <AppNavbar />
      <Container maxWidth="lg" sx={{ py: 4 }}>
        {/* Header */}
        <Box sx={{ display: 'flex', flexWrap: 'wrap', alignItems: 'flex-start', gap: 2, mb: 3 }}>
          <Box sx={{ flex: 1, minWidth: 0 }}>
            <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, flexWrap: 'wrap', mb: 0.5 }}>
              <Typography variant="h5" fontWeight={700}>{plan.name}</Typography>
              <Chip label={goalCfg.label} color={goalCfg.color} size="small" />
            </Box>
            <Typography color="text.secondary" sx={{ mb: 1 }}>{plan.description}</Typography>
            <Box sx={{ display: 'flex', gap: 3, flexWrap: 'wrap' }}>
              <Typography variant="body2" color="text.secondary">
                <strong>Calories:</strong> {plan.caloriesMin}–{plan.caloriesMax} kcal
              </Typography>
              {assignedLabel && (
                <Typography variant="body2" color="text.secondary">
                  <strong>Assigned:</strong> {assignedLabel}
                </Typography>
              )}
            </Box>
          </Box>
          <Button variant="outlined" onClick={() => navigate('/plans')}>
            Browse Other Plans
          </Button>
        </Box>

        {/* Day tabs */}
        <Tabs
          value={dayIndex}
          onChange={(_, v) => setDayIndex(v)}
          variant="scrollable"
          scrollButtons="auto"
          sx={{ mb: 3, borderBottom: '1px solid', borderColor: 'divider' }}
        >
          {DAYS.map((day, i) => (
            <Tab key={day} label={isMobile ? day.slice(0, 3) : day} value={i} sx={{ fontWeight: 600, textTransform: 'none' }} />
          ))}
        </Tabs>

        {/* Meals grid */}
        {dayData ? (
          <Grid container spacing={2}>
            {dayData.meals.map((meal) => (
              <Grid key={meal.mealType} xs={12} sm={6}>
                <Card variant="outlined" sx={{ height: '100%' }}>
                  <CardContent>
                    <Typography variant="overline" color="primary" fontWeight={700} display="block">
                      {meal.mealType}
                    </Typography>
                    <Typography variant="subtitle1" fontWeight={700} gutterBottom>
                      {meal.name}
                    </Typography>
                    <Typography variant="body2" color="text.secondary" sx={{ mb: 2 }}>
                      {meal.description}
                    </Typography>
                    <Typography variant="caption" color="text.secondary">
                      {meal.estimatedCalories} kcal · {meal.estimatedProteinG}g protein · {meal.estimatedCarbsG}g carbs
                    </Typography>
                  </CardContent>
                </Card>
              </Grid>
            ))}
          </Grid>
        ) : (
          <Typography color="text.secondary">No meals scheduled for this day.</Typography>
        )}
      </Container>
    </>
  );
}
