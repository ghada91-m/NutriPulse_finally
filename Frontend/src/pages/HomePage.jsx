import { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  Alert,
  Avatar,
  Box,
  Button,
  Container,
  Dialog,
  DialogActions,
  DialogContent,
  DialogContentText,
  DialogTitle,
  IconButton,
  Paper,
  Skeleton,
  Typography,
} from '@mui/material';
import Grid from '@mui/material/Grid';
import { Add, Bedtime, BoltOutlined, Delete, Edit, Restaurant } from '@mui/icons-material';
import AppNavbar from '../components/AppNavbar';
import HydrationCard from '../components/HydrationCard';
import ActivityCard from '../components/ActivityCard';
import EditActivityDialog from '../components/EditActivityDialog';
import AddMealDialog from '../components/AddMealDialog';
import EditMealDialog from '../components/EditMealDialog';
import MacrosCard from '../components/MacrosCard';
import { useAuth } from '../contexts/AuthContext';
import { getTodaysMeals, updateDailyActivity } from '../api/dailyLogApi';
import { deleteMeal } from '../api/mealsApi';

const AVATAR_COLORS = ['#4CAF50', '#2196F3', '#FF9800', '#9C27B0', '#F44336', '#00BCD4'];

function formatSleep(decimal) {
  const h = Math.floor(decimal);
  const m = Math.round((decimal - h) * 60);
  if (h === 0 && m === 0) return '0h';
  if (h === 0) return `${m}m`;
  if (m === 0) return `${h}h`;
  return `${h}h ${m}m`;
}

function mealCalories(meal) {
  return Math.round((meal.proteinG + meal.carbsG) * 4);
}

function getGreeting() {
  const hour = new Date().getHours();
  if (hour < 12) return 'Good morning';
  if (hour < 17) return 'Good afternoon';
  return 'Good evening';
}

function MealItem({ meal, index, onEdit, onDelete }) {
  const calories = mealCalories(meal);
  const avatarBg = AVATAR_COLORS[index % AVATAR_COLORS.length];

  return (
    <Paper
      elevation={0}
      sx={{
        p: 2,
        borderRadius: 3,
        display: 'flex',
        alignItems: 'center',
        gap: 2,
        border: '1px solid',
        borderColor: 'divider',
        transition: 'box-shadow 0.2s',
        '&:hover': { boxShadow: 2 },
      }}
    >
      <Avatar sx={{ bgcolor: avatarBg, width: 52, height: 52, borderRadius: 2.5 }}>
        <Restaurant sx={{ fontSize: 26 }} />
      </Avatar>

      <Box sx={{ flex: 1, minWidth: 0 }}>
        <Typography variant="body1" fontWeight={600} noWrap>
          {meal.name}
        </Typography>
        <Typography variant="body2" color="text.secondary">
          {Math.round(meal.proteinG)}g protein &middot; {Math.round(meal.carbsG)}g carbs
        </Typography>
      </Box>

      <Box sx={{ textAlign: 'right', flexShrink: 0 }}>
        <Typography variant="h6" fontWeight={700} sx={{ lineHeight: 1 }}>
          {calories.toLocaleString()}
        </Typography>
        <Typography variant="caption" color="text.secondary" fontWeight={600} sx={{ letterSpacing: 0.5 }}>
          KCAL
        </Typography>
      </Box>

      <Box sx={{ display: 'flex', flexDirection: 'column', gap: 0.5, flexShrink: 0 }}>
        <IconButton size="small" onClick={() => onEdit(meal.id)} sx={{ color: 'primary.main' }}>
          <Edit fontSize="small" />
        </IconButton>
        <IconButton size="small" onClick={() => onDelete(meal.id, meal.name)} sx={{ color: 'error.main' }}>
          <Delete fontSize="small" />
        </IconButton>
      </Box>
    </Paper>
  );
}

function MealsSkeleton() {
  return (
    <Box sx={{ display: 'flex', flexDirection: 'column', gap: 1.5 }}>
      {[1, 2, 3].map((i) => (
        <Paper key={i} elevation={0} sx={{ p: 2, borderRadius: 3, border: '1px solid', borderColor: 'divider', display: 'flex', gap: 2 }}>
          <Skeleton variant="rounded" width={52} height={52} sx={{ borderRadius: 2.5, flexShrink: 0 }} />
          <Box sx={{ flex: 1 }}>
            <Skeleton width="60%" height={22} />
            <Skeleton width="40%" height={18} sx={{ mt: 0.5 }} />
          </Box>
          <Box sx={{ textAlign: 'right' }}>
            <Skeleton width={48} height={28} />
            <Skeleton width={32} height={16} sx={{ mt: 0.5, ml: 'auto' }} />
          </Box>
        </Paper>
      ))}
    </Box>
  );
}

export default function HomePage() {
  const navigate = useNavigate();
  const { token, isAdmin } = useAuth();

  // Redirect admin users straight to the admin dashboard
  useEffect(() => {
    if (isAdmin) navigate('/admin', { replace: true });
  }, [isAdmin, navigate]);
  const [meals, setMeals]     = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError]     = useState(null);
  const [dialogOpen, setDialogOpen] = useState(false);
  const [refreshKey, setRefreshKey] = useState(0);
  const [activity, setActivity] = useState({ waterCups: 0, steps: 0, sleepHours: 0 });
  const [macros, setMacros]     = useState({ proteinG: 0, carbsG: 0 });

  const [editActivity, setEditActivity] = useState(null); // 'sleep' | 'steps' | null
  const [editMealId, setEditMealId]   = useState(null);
  const [deletePending, setDeletePending] = useState(null); // { id, name }
  const [deleting, setDeleting]       = useState(false);

  const today = new Date().toLocaleDateString('en-US', {
    weekday: 'long',
    year: 'numeric',
    month: 'long',
    day: 'numeric',
  });

  useEffect(() => {
    let cancelled = false;

    async function fetchMeals() {
      setLoading(true);
      setError(null);
      try {
        const { data } = await getTodaysMeals(token);
        if (!cancelled) {
          setMeals(data.meals ?? []);
          setActivity({
            waterCups:  data.waterCups  ?? 0,
            steps:      data.steps      ?? 0,
            sleepHours: data.sleepHours ?? 0,
          });
          setMacros({
            proteinG: data.totalProteinG ?? 0,
            carbsG:   data.totalCarbsG   ?? 0,
          });
        }
      } catch {
        if (!cancelled) setError('Could not load meals. Please try again.');
      } finally {
        if (!cancelled) setLoading(false);
      }
    }

    fetchMeals();
    return () => { cancelled = true; };
  }, [token, refreshKey]);

  const handleActivitySave = async (value) => {
    const updated = {
      waterCups:  activity.waterCups,
      steps:      activity.steps,
      sleepHours: activity.sleepHours,
      [editActivity === 'sleep' ? 'sleepHours' : 'steps']: value,
    };
    await updateDailyActivity(token, updated);
    setActivity(prev => ({
      ...prev,
      [editActivity === 'sleep' ? 'sleepHours' : 'steps']: value,
    }));
  };

  const handleDeleteConfirm = async () => {
    if (!deletePending) return;
    setDeleting(true);
    try {
      await deleteMeal(token, deletePending.id);
      setDeletePending(null);
      setRefreshKey(k => k + 1);
    } catch {
      setDeletePending(null);
    } finally {
      setDeleting(false);
    }
  };

  const handleCupsSave = async (cups) => {
    try {
      await updateDailyActivity(token, {
        waterCups:  cups,
        steps:      activity.steps,
        sleepHours: activity.sleepHours,
      });
      setActivity(prev => ({ ...prev, waterCups: cups }));
    } catch {
      // UI already reflects the optimistic value; fail silently
    }
  };

  return (
    <Box sx={{ minHeight: '100vh', bgcolor: 'background.default' }}>
      <AppNavbar />

      <Container maxWidth="lg" sx={{ py: 4 }}>
        {/* Welcome Header */}
        <Box sx={{ display: 'flex', alignItems: 'flex-start', justifyContent: 'space-between', mb: 4, flexWrap: 'wrap', gap: 2 }}>
          <Box>
            <Typography variant="h5" fontWeight={700} color="text.primary">
              {getGreeting()}!
            </Typography>
            <Typography variant="body2" color="text.secondary" sx={{ mt: 0.5 }}>
              {today}
            </Typography>
          </Box>

          <Button
            variant="contained"
            startIcon={<Add />}
            sx={{ borderRadius: 2, fontWeight: 600 }}
            onClick={() => setDialogOpen(true)}
          >
            Log Meal
          </Button>
        </Box>

        {/* Hydration Tracker */}
        <Typography variant="subtitle1" fontWeight={600} color="text.secondary" sx={{ mb: 2, textTransform: 'uppercase', letterSpacing: 0.5, fontSize: 12 }}>
          Hydration
        </Typography>
        <Box sx={{ mb: 4 }}>
          <HydrationCard initialCups={activity.waterCups} onSave={handleCupsSave} />
        </Box>

        {/* Activity cards */}
        <Typography variant="subtitle1" fontWeight={600} color="text.secondary" sx={{ mb: 2, textTransform: 'uppercase', letterSpacing: 0.5, fontSize: 12 }}>
          Activity
        </Typography>
        <Grid container spacing={2} sx={{ mb: 4 }}>
          <Grid size={{ xs: 6 }}>
            <ActivityCard
              icon={<Bedtime sx={{ fontSize: 30 }} />}
              value={formatSleep(activity.sleepHours)}
              label="Sleep Quality"
              bgcolor="#FEFCE8"
              color="#78350F"
              onClick={() => setEditActivity('sleep')}
            />
          </Grid>
          <Grid size={{ xs: 6 }}>
            <ActivityCard
              icon={<BoltOutlined sx={{ fontSize: 30 }} />}
              value={activity.steps.toLocaleString()}
              label="Steps Today"
              bgcolor="#FFF1F2"
              color="#9F1239"
              onClick={() => setEditActivity('steps')}
            />
          </Grid>
        </Grid>

        {/* Macros */}
        <Typography variant="subtitle1" fontWeight={600} color="text.secondary" sx={{ mb: 2, textTransform: 'uppercase', letterSpacing: 0.5, fontSize: 12 }}>
          Macros
        </Typography>
        <Box sx={{ mb: 4 }}>
          <MacrosCard proteinG={macros.proteinG} carbsG={macros.carbsG} />
        </Box>

        {/* Today's Meals */}
        <Box sx={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', mb: 2 }}>
          <Typography variant="h6" fontWeight={700} color="text.primary">
            Today&apos;s Meals
          </Typography>
          <Button size="small" color="primary" sx={{ fontWeight: 600 }}>
            See all
          </Button>
        </Box>

        {loading && <MealsSkeleton />}

        {error && (
          <Alert severity="error" sx={{ borderRadius: 2 }}>
            {error}
          </Alert>
        )}

        {!loading && !error && meals.length === 0 && (
          <Paper elevation={0} sx={{ p: 4, borderRadius: 3, border: '1px solid', borderColor: 'divider', textAlign: 'center' }}>
            <Restaurant sx={{ fontSize: 48, color: 'action.disabled', mb: 1 }} />
            <Typography variant="body1" color="text.secondary" sx={{ mb: 2 }}>
              No meals logged today yet.
            </Typography>
            <Button
              variant="contained"
              startIcon={<Add />}
              sx={{ borderRadius: 2, fontWeight: 600 }}
              onClick={() => setDialogOpen(true)}
            >
              Log Meal
            </Button>
          </Paper>
        )}

        {!loading && !error && meals.length > 0 && (
          <Box sx={{ display: 'flex', flexDirection: 'column', gap: 1.5 }}>
            {meals.map((meal, index) => (
              <MealItem
                key={meal.id}
                meal={meal}
                index={index}
                onEdit={(id) => setEditMealId(id)}
                onDelete={(id, name) => setDeletePending({ id, name })}
              />
            ))}
          </Box>
        )}
      </Container>

      <AddMealDialog
        open={dialogOpen}
        onClose={() => setDialogOpen(false)}
        onMealAdded={() => setRefreshKey(k => k + 1)}
      />

      <EditActivityDialog
        open={editActivity !== null}
        type={editActivity ?? 'sleep'}
        currentValue={editActivity === 'sleep' ? activity.sleepHours : activity.steps}
        onClose={() => setEditActivity(null)}
        onSave={handleActivitySave}
      />

      <EditMealDialog
        open={editMealId !== null}
        mealId={editMealId}
        onClose={() => setEditMealId(null)}
        onMealUpdated={() => setRefreshKey(k => k + 1)}
      />

      {/* Delete confirmation */}
      <Dialog
        open={deletePending !== null}
        onClose={() => !deleting && setDeletePending(null)}
        slotProps={{ paper: { sx: { borderRadius: 3 } } }}
      >
        <DialogTitle fontWeight={700}>Delete meal?</DialogTitle>
        <DialogContent>
          <DialogContentText>
            <strong>{deletePending?.name}</strong> will be permanently removed from today&apos;s log.
          </DialogContentText>
        </DialogContent>
        <DialogActions sx={{ px: 3, pb: 2, gap: 1 }}>
          <Button onClick={() => setDeletePending(null)} disabled={deleting}>
            Cancel
          </Button>
          <Button
            variant="contained"
            color="error"
            onClick={handleDeleteConfirm}
            loading={deleting}
            sx={{ borderRadius: 2, fontWeight: 600 }}
          >
            Delete
          </Button>
        </DialogActions>
      </Dialog>

    </Box>
  );
}
