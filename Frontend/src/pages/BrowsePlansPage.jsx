import { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  Alert, Box, Button, Card, CardActions, CardContent, Chip, CircularProgress,
  Container, Grid, Snackbar, ToggleButton, ToggleButtonGroup, Typography,
} from '@mui/material';
import { CheckCircle } from '@mui/icons-material';
import AppNavbar from '../components/AppNavbar';
import { useAuth } from '../contexts/AuthContext';
import { getAllPlans, getMyPlan, selectPlan } from '../api/dietaryPlansApi';
import { extractErrorMessage } from '../utils/apiError';

const GOAL_CONFIG = {
  WeightLoss: { label: 'Weight Loss', color: 'warning' },
  Maintenance: { label: 'Maintenance', color: 'info' },
  WeightGain: { label: 'Weight Gain', color: 'success' },
};

const FILTERS = [
  { value: 'All', label: 'All' },
  { value: 'WeightLoss', label: 'Weight Loss' },
  { value: 'Maintenance', label: 'Maintenance' },
  { value: 'WeightGain', label: 'Weight Gain' },
];

export default function BrowsePlansPage() {
  const navigate = useNavigate();
  const { token } = useAuth();

  const [plans, setPlans] = useState([]);
  const [currentPlanId, setCurrentPlanId] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [goalFilter, setGoalFilter] = useState('All');
  const [selectingId, setSelectingId] = useState(null);
  const [snackbar, setSnackbar] = useState({ open: false, message: '', severity: 'success' });

  useEffect(() => {
    let cancelled = false;
    (async () => {
      try {
        const [plansRes, myPlanRes] = await Promise.allSettled([
          getAllPlans(token),
          getMyPlan(token),
        ]);
        if (cancelled) return;
        if (plansRes.status === 'fulfilled') setPlans(plansRes.value.data);
        else setError(extractErrorMessage(plansRes.reason));
        if (myPlanRes.status === 'fulfilled') setCurrentPlanId(myPlanRes.value.data.planId);
      } finally {
        if (!cancelled) setLoading(false);
      }
    })();
    return () => { cancelled = true; };
  }, [token]);

  const handleSelect = async (id) => {
    setSelectingId(id);
    try {
      const { data } = await selectPlan(token, id);
      setSnackbar({ open: true, message: data.message, severity: 'success' });
      const { data: planData } = await getMyPlan(token);
      setCurrentPlanId(planData.planId);
    } catch (err) {
      setSnackbar({ open: true, message: extractErrorMessage(err), severity: 'error' });
    } finally {
      setSelectingId(null);
    }
  };

  const closeSnackbar = () => setSnackbar((s) => ({ ...s, open: false }));

  const filtered = goalFilter === 'All' ? plans : plans.filter((p) => p.goal === goalFilter);

  return (
    <>
      <AppNavbar />
      <Container maxWidth="lg" sx={{ py: 4 }}>
        <Typography variant="h5" fontWeight={700} gutterBottom>
          Browse Dietary Plans
        </Typography>

        <ToggleButtonGroup
          value={goalFilter}
          exclusive
          onChange={(_, v) => { if (v) setGoalFilter(v); }}
          size="small"
          sx={{ mb: 3, flexWrap: 'wrap', gap: 0.5 }}
        >
          {FILTERS.map(({ value, label }) => (
            <ToggleButton key={value} value={value} sx={{ textTransform: 'none', fontWeight: 600 }}>
              {label}
            </ToggleButton>
          ))}
        </ToggleButtonGroup>

        {loading ? (
          <Box sx={{ display: 'flex', justifyContent: 'center', pt: 6 }}>
            <CircularProgress />
          </Box>
        ) : error ? (
          <Alert severity="error">{error}</Alert>
        ) : filtered.length === 0 ? (
          <Typography color="text.secondary">No plans found for this goal.</Typography>
        ) : (
          <Grid container spacing={2}>
            {filtered.map((plan) => {
              const isCurrent = plan.id === currentPlanId;
              const goalCfg = GOAL_CONFIG[plan.goal] ?? { label: plan.goal, color: 'default' };
              return (
                <Grid key={plan.id} xs={12} sm={6} md={4}>
                  <Card
                    variant="outlined"
                    sx={{
                      height: '100%',
                      display: 'flex',
                      flexDirection: 'column',
                      ...(isCurrent && { border: '2px solid', borderColor: 'success.main' }),
                    }}
                  >
                    <CardContent sx={{ flex: 1 }}>
                      <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', mb: 1 }}>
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
                      <Typography variant="subtitle1" fontWeight={700} gutterBottom>
                        {plan.name}
                      </Typography>
                      <Typography variant="body2" color="text.secondary" sx={{ mb: 1.5 }}>
                        {plan.description}
                      </Typography>
                      <Typography variant="body2" fontWeight={600}>
                        {plan.caloriesMin}–{plan.caloriesMax} kcal / day
                      </Typography>
                    </CardContent>
                    <CardActions sx={{ px: 2, pb: 2, gap: 1 }}>
                      <Button size="small" variant="outlined" onClick={() => navigate(`/plans/${plan.id}`)}>
                        View Details
                      </Button>
                      <Button
                        size="small"
                        variant="contained"
                        disabled={isCurrent || selectingId === plan.id}
                        onClick={() => handleSelect(plan.id)}
                      >
                        {selectingId === plan.id ? 'Selecting…' : isCurrent ? 'Selected' : 'Select'}
                      </Button>
                    </CardActions>
                  </Card>
                </Grid>
              );
            })}
          </Grid>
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
