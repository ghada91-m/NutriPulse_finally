import { useState, useEffect } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import {
  Alert, Box, Button, Card, CardContent, Chip, CircularProgress,
  Container, Grid, Snackbar, Tab, Tabs, Typography, useMediaQuery, useTheme,
} from '@mui/material';
import { ArrowBack, CheckCircle } from '@mui/icons-material';
import AppNavbar from '../components/AppNavbar';
import { useAuth } from '../contexts/AuthContext';
import { getPlanById, getMyPlan, selectPlan } from '../api/dietaryPlansApi';
import { extractErrorMessage } from '../utils/apiError';

const DAYS = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

const GOAL_CONFIG = {
  WeightLoss: { label: 'Weight Loss', color: 'warning' },
  Maintenance: { label: 'Maintenance', color: 'info' },
  WeightGain: { label: 'Weight Gain', color: 'success' },
};

function getDefaultDayIndex() {
  const jsDay = new Date().getDay();
  if (jsDay === 0 || jsDay === 6) return 0;
  return jsDay - 1;
}

export default function PlanDetailPage() {
  const navigate = useNavigate();
  const { id } = useParams();
  const { token } = useAuth();
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('sm'));

  const [plan, setPlan] = useState(null);
  const [currentPlanId, setCurrentPlanId] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [dayIndex, setDayIndex] = useState(getDefaultDayIndex);
  const [selecting, setSelecting] = useState(false);
  const [snackbar, setSnackbar] = useState({ open: false, message: '', severity: 'success' });

  useEffect(() => {
    let cancelled = false;
    (async () => {
      try {
        const [planRes, myPlanRes] = await Promise.allSettled([
          getPlanById(token, id),
          getMyPlan(token),
        ]);
        if (cancelled) return;
        if (planRes.status === 'fulfilled') setPlan(planRes.value.data);
        else setError(extractErrorMessage(planRes.reason));
        if (myPlanRes.status === 'fulfilled') setCurrentPlanId(myPlanRes.value.data.planId);
      } finally {
        if (!cancelled) setLoading(false);
      }
    })();
    return () => { cancelled = true; };
  }, [token, id]);

  const handleSelect = async () => {
    setSelecting(true);
    try {
      const { data } = await selectPlan(token, id);
      setCurrentPlanId(Number(id));
      setSnackbar({ open: true, message: data.message, severity: 'success' });
    } catch (err) {
      setSnackbar({ open: true, message: extractErrorMessage(err), severity: 'error' });
    } finally {
      setSelecting(false);
    }
  };

  const closeSnackbar = () => setSnackbar((s) => ({ ...s, open: false }));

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

  if (error || !plan) {
    return (
      <>
        <AppNavbar />
        <Container maxWidth="sm" sx={{ pt: 10, textAlign: 'center' }}>
          <Typography color="error">{error || 'Plan not found.'}</Typography>
          <Button sx={{ mt: 2 }} onClick={() => navigate('/plans')}>Back to Plans</Button>
        </Container>
      </>
    );
  }

  const goalCfg = GOAL_CONFIG[plan.goal] ?? { label: plan.goal, color: 'default' };
  const isCurrent = Number(id) === currentPlanId;
  const dayData = plan.weeklySchedule?.[dayIndex];

  return (
    <>
      <AppNavbar />
      <Container maxWidth="lg" sx={{ py: 4 }}>
        <Button startIcon={<ArrowBack />} onClick={() => navigate('/plans')} sx={{ mb: 2 }}>
          Back to Plans
        </Button>

        {/* Header */}
        <Box sx={{ display: 'flex', flexWrap: 'wrap', alignItems: 'flex-start', gap: 2, mb: 3 }}>
          <Box sx={{ flex: 1, minWidth: 0 }}>
            <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, flexWrap: 'wrap', mb: 0.5 }}>
              <Typography variant="h5" fontWeight={700}>{plan.name}</Typography>
              <Chip label={goalCfg.label} color={goalCfg.color} size="small" />
              {isCurrent && (
                <Chip
                  icon={<CheckCircle fontSize="small" />}
                  label="Current Plan"
                  color="success"
                  size="small"
                  variant="outlined"
                />
              )}
            </Box>
            <Typography color="text.secondary" sx={{ mb: 1 }}>{plan.description}</Typography>
            <Typography variant="body2" color="text.secondary">
              <strong>Calories:</strong> {plan.caloriesMin}–{plan.caloriesMax} kcal / day
            </Typography>
          </Box>
          <Button
            variant="contained"
            disabled={isCurrent || selecting}
            onClick={handleSelect}
          >
            {selecting ? 'Selecting…' : isCurrent ? 'Current Plan' : 'Select This Plan'}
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

      <Snackbar
        open={snackbar.open}
        autoHideDuration={4000}
        onClose={closeSnackbar}
        anchorOrigin={{ vertical: 'bottom', horizontal: 'center' }}
      >
        <Alert severity={snackbar.severity} onClose={closeSnackbar} sx={{ width: '100%' }}>
          {snackbar.message}
        </Alert>
      </Snackbar>
    </>
  );
}
