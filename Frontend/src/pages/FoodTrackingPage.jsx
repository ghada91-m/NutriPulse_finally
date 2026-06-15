import { useEffect, useState } from 'react';
import {
  Alert,
  Avatar,
  Box,
  Button,
  Chip,
  CircularProgress,
  Container,
  IconButton,
  InputAdornment,
  Paper,
  Skeleton,
  TextField,
  Typography,
} from '@mui/material';
import Grid from '@mui/material/Grid';
import {
  Add,
  AddCircleOutlined,
  CameraAlt,
  Clear,
  EditNote,
  QrCodeScanner,
  Restaurant,
  Search,
} from '@mui/icons-material';
import AppNavbar from '../components/AppNavbar';
import AddMealDialog from '../components/AddMealDialog';
import BarcodeScannerDialog from '../components/BarcodeScannerDialog';
import AiScanDialog from '../components/AiScanDialog';
import { useAuth } from '../contexts/AuthContext';
import { getRecentMeals, getDailyProgress, searchIngredients } from '../api/foodTrackingApi';
import { getIngredientByBarcode } from '../api/ingredientsApi';

// ─── Constants ─────────────────────────────────────────────────────────────
const AVATAR_COLORS = ['#4CAF50', '#2196F3', '#FF9800', '#9C27B0', '#F44336', '#00BCD4'];

const QUICK_ACTIONS = [
  {
    icon: <QrCodeScanner sx={{ fontSize: 28 }} />,
    title: 'Barcode scanner',
    subtitle: 'Instant entry',
    color: '#E8F5E9',
    iconColor: '#2E7D32',
  },
  {
    icon: <EditNote sx={{ fontSize: 28 }} />,
    title: 'Add meal manually',
    subtitle: 'Custom details',
    color: '#E3F2FD',
    iconColor: '#1565C0',
  },
];

// ─── Sub-components ────────────────────────────────────────────────────────

function SearchBar({ value, onChange, onClear }) {
  return (
    <TextField
      fullWidth
      placeholder="Search food database..."
      value={value}
      onChange={(e) => onChange(e.target.value)}
      slotProps={{
        input: {
          startAdornment: (
            <InputAdornment position="start">
              <Search color="action" />
            </InputAdornment>
          ),
          endAdornment: value ? (
            <InputAdornment position="end">
              <IconButton size="small" onClick={onClear}>
                <Clear fontSize="small" />
              </IconButton>
            </InputAdornment>
          ) : null,
        },
      }}
      sx={{
        '& .MuiOutlinedInput-root': {
          borderRadius: 3,
          bgcolor: 'action.hover',
        },
      }}
    />
  );
}

function QuickActionCard({ icon, title, subtitle, color, iconColor, onClick }) {
  return (
    <Paper
      elevation={0}
      onClick={onClick}
      sx={{
        p: 2.5,
        borderRadius: 3,
        border: '1px solid',
        borderColor: 'divider',
        cursor: 'pointer',
        transition: 'box-shadow 0.2s, transform 0.15s',
        '&:hover': { boxShadow: 3, transform: 'translateY(-2px)' },
        display: 'flex',
        flexDirection: 'column',
        alignItems: 'flex-start',
        gap: 1.5,
      }}
    >
      <Avatar sx={{ bgcolor: color, color: iconColor, width: 44, height: 44 }}>
        {icon}
      </Avatar>
      <Box>
        <Typography variant="body1" fontWeight={700}>
          {title}
        </Typography>
        <Typography variant="caption" color="text.secondary">
          {subtitle}
        </Typography>
      </Box>
    </Paper>
  );
}

function AiScanBanner({ onLaunch }) {
  return (
    <Paper
      elevation={0}
      sx={{
        position: 'relative',
        overflow: 'hidden',
        borderRadius: 3,
        height: 180,
        display: 'flex',
        alignItems: 'flex-end',
        p: 3,
        background: 'linear-gradient(135deg, #1B5E20 0%, #2E7D32 50%, #43A047 100%)',
        cursor: 'pointer',
        transition: 'box-shadow 0.3s',
        '&:hover': { boxShadow: 6 },
      }}
      onClick={onLaunch}
    >
      {/* Decorative circles */}
      <Box
        sx={{
          position: 'absolute',
          top: -30,
          right: -30,
          width: 140,
          height: 140,
          borderRadius: '50%',
          bgcolor: 'rgba(255,255,255,0.08)',
        }}
      />
      <Box
        sx={{
          position: 'absolute',
          top: 20,
          right: 40,
          width: 80,
          height: 80,
          borderRadius: '50%',
          bgcolor: 'rgba(255,255,255,0.05)',
        }}
      />

      {/* Camera icon */}
      <CameraAlt
        sx={{
          position: 'absolute',
          top: 24,
          right: 24,
          fontSize: 48,
          color: 'rgba(255,255,255,0.15)',
        }}
      />

      <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-end', width: '100%', zIndex: 1 }}>
        <Box>
          <Typography variant="h6" fontWeight={700} sx={{ color: '#fff' }}>
            Try AI Scan
          </Typography>
          <Typography variant="body2" sx={{ color: 'rgba(255,255,255,0.8)' }}>
            Just take a photo of your plate
          </Typography>
        </Box>
        <Button
          variant="contained"
          size="small"
          sx={{
            bgcolor: '#fff',
            color: 'primary.main',
            fontWeight: 700,
            borderRadius: 5,
            px: 2.5,
            '&:hover': { bgcolor: '#f5f5f5' },
          }}
          onClick={(e) => { e.stopPropagation(); onLaunch(); }}
        >
          Launch
        </Button>
      </Box>
    </Paper>
  );
}

function RecentMealItem({ meal, index }) {
  const calories = Math.round((meal.proteinG + meal.carbsG) * 4);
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
          {calories} kcal
        </Typography>
      </Box>

      <Box sx={{ display: 'flex', gap: 0.5, flexShrink: 0 }}>
        <Chip
          label={`P: ${Math.round(meal.proteinG)}g`}
          size="small"
          sx={{
            bgcolor: '#FFF9C4',
            color: '#5D4037',
            fontWeight: 700,
            fontSize: 11,
            height: 24,
          }}
        />
        <Chip
          label={`C: ${Math.round(meal.carbsG)}g`}
          size="small"
          sx={{
            bgcolor: '#E8F5E9',
            color: '#2E7D32',
            fontWeight: 700,
            fontSize: 11,
            height: 24,
          }}
        />
      </Box>

    </Paper>
  );
}

function DailyProgressCard({ consumed, goal }) {
  const percentage = goal > 0 ? Math.min(Math.round((consumed / goal) * 100), 100) : 0;
  const remaining = Math.max(goal - consumed, 0);

  return (
    <Paper
      elevation={0}
      sx={{
        p: 3,
        borderRadius: 3,
        border: '1px solid',
        borderColor: 'divider',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'space-between',
        bgcolor: 'background.paper',
      }}
    >
      <Box>
        <Typography variant="subtitle1" fontWeight={700}>
          Daily Progress
        </Typography>
        <Typography variant="body2" color="text.secondary" sx={{ mb: 2 }}>
          {consumed.toLocaleString()} kcal tracked today
        </Typography>

        <Box sx={{ display: 'flex', gap: 4 }}>
          <Box>
            <Typography variant="caption" color="text.secondary">
              Goal
            </Typography>
            <Typography variant="body1" fontWeight={700}>
              {goal.toLocaleString()}
            </Typography>
          </Box>
          <Box>
            <Typography variant="caption" color="text.secondary">
              Left
            </Typography>
            <Typography variant="body1" fontWeight={700} color="primary.main">
              {remaining.toLocaleString()}
            </Typography>
          </Box>
        </Box>
      </Box>

      {/* Vitality Ring */}
      <Box sx={{ position: 'relative', display: 'inline-flex' }}>
        {/* Background track */}
        <CircularProgress
          variant="determinate"
          value={100}
          size={88}
          thickness={4}
          sx={{ color: 'divider', position: 'absolute' }}
        />
        {/* Progress indicator */}
        <CircularProgress
          variant="determinate"
          value={percentage}
          size={88}
          thickness={4}
          sx={{
            color: 'primary.main',
            '& .MuiCircularProgress-circle': {
              strokeLinecap: 'round',
            },
          }}
        />
        <Box
          sx={{
            position: 'absolute',
            top: 0,
            left: 0,
            bottom: 0,
            right: 0,
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
          }}
        >
          <Typography variant="h6" fontWeight={800} color="primary.main">
            {percentage}%
          </Typography>
        </Box>
      </Box>
    </Paper>
  );
}

function SearchResultItem({ ingredient, onAdd }) {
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
      <Avatar sx={{ bgcolor: '#E8F5E9', color: '#2E7D32', width: 44, height: 44, borderRadius: 2 }}>
        <Restaurant sx={{ fontSize: 22 }} />
      </Avatar>

      <Box sx={{ flex: 1, minWidth: 0 }}>
        <Typography variant="body1" fontWeight={600} noWrap>
          {ingredient.name}
        </Typography>
        <Typography variant="caption" color="text.secondary">
          {ingredient.proteinPer100g}g protein · {ingredient.carbsPer100g}g carbs per 100g
        </Typography>
      </Box>

      <IconButton size="small" color="primary" onClick={() => onAdd(ingredient)}>
        <AddCircleOutlined />
      </IconButton>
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

// ─── Main Page ─────────────────────────────────────────────────────────────

export default function FoodTrackingPage() {
  const { token } = useAuth();

  const [meals, setMeals] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  const [searchQuery, setSearchQuery] = useState('');
  const [ingredients, setIngredients] = useState([]);
  const [loadingIngredients, setLoadingIngredients] = useState(false);

  const [dailyCalories, setDailyCalories] = useState(0);
  const [calorieGoal, setCalorieGoal] = useState(2200);

  const [addMealOpen, setAddMealOpen] = useState(false);
  const [scannerOpen, setScannerOpen] = useState(false);
  const [scanResult, setScanResult] = useState(null); // { product } or { notFound, barcode }
  const [scanLoading, setScanLoading] = useState(false);
  const [aiScanOpen, setAiScanOpen] = useState(false);
  const [refreshKey, setRefreshKey] = useState(0);

  // Fetch recent meals and daily progress
  useEffect(() => {
    let cancelled = false;

    async function fetchData() {
      setLoading(true);
      setError(null);
      try {
        const [mealsRes, progressRes] = await Promise.all([
          getRecentMeals(token),
          getDailyProgress(token).catch(() => ({ data: {} })),
        ]);

        if (!cancelled) {
          const mealsData = mealsRes.data.meals ?? mealsRes.data ?? [];
          setMeals(Array.isArray(mealsData) ? mealsData : []);

          const progress = progressRes.data;
          const totalProtein = progress.totalProteinG ?? 0;
          const totalCarbs = progress.totalCarbsG ?? 0;
          setDailyCalories(Math.round((totalProtein + totalCarbs) * 4));
          setCalorieGoal(progress.suggestedCalories ?? 2200);
        }
      } catch {
        if (!cancelled) setError('Could not load meals. Please try again.');
      } finally {
        if (!cancelled) setLoading(false);
      }
    }

    fetchData();
    return () => { cancelled = true; };
  }, [token, refreshKey]);

  // Fetch ingredients for search
  useEffect(() => {
    if (!searchQuery.trim()) {
      setIngredients([]);
      return;
    }

    let cancelled = false;
    const timer = setTimeout(async () => {
      setLoadingIngredients(true);
      try {
        const { data } = await searchIngredients(token, searchQuery.trim());
        if (!cancelled) {
          setIngredients((Array.isArray(data) ? data : []).slice(0, 10));
        }
      } catch {
        if (!cancelled) setIngredients([]);
      } finally {
        if (!cancelled) setLoadingIngredients(false);
      }
    }, 300);

    return () => { cancelled = true; clearTimeout(timer); };
  }, [searchQuery, token]);

  const handleClearAll = () => {
    setMeals([]);
  };

  const handleAiScanLaunch = () => {
    setAiScanOpen(true);
  };

  const handleBarcodeDetected = async (barcode) => {
    setScannerOpen(false);
    setScanLoading(true);
    setScanResult(null);
    try {
      const { data } = await getIngredientByBarcode(token, barcode);
      setScanResult({ product: data });
    } catch (err) {
      if (err.response?.status === 404) {
        setScanResult({ notFound: true, barcode });
      }
    } finally {
      setScanLoading(false);
    }
  };

  return (
    <Box sx={{ minHeight: '100vh', bgcolor: 'background.default' }}>
      <AppNavbar />

      <Container maxWidth="lg" sx={{ py: 4 }}>
        {/* ── Hero Section ────────────────────────────────────── */}
        <Box sx={{ mb: 4 }}>
          <Typography variant="h5" fontWeight={800} sx={{ mb: 2.5, letterSpacing: -0.5 }}>
            What are you eating?
          </Typography>
          <SearchBar
            value={searchQuery}
            onChange={setSearchQuery}
            onClear={() => setSearchQuery('')}
          />
        </Box>

        {/* ── Search Results ──────────────────────────────────── */}
        {searchQuery.trim() && (
          <Box sx={{ mb: 4 }}>
            <Typography variant="subtitle1" fontWeight={600} color="text.secondary" sx={{ mb: 2, textTransform: 'uppercase', letterSpacing: 0.5, fontSize: 12 }}>
              Search Results
            </Typography>

            {loadingIngredients && <MealsSkeleton />}

            {!loadingIngredients && ingredients.length === 0 && (
              <Paper elevation={0} sx={{ p: 3, borderRadius: 3, border: '1px solid', borderColor: 'divider', textAlign: 'center' }}>
                <Typography variant="body2" color="text.secondary">
                  No ingredients found for &ldquo;{searchQuery}&rdquo;
                </Typography>
              </Paper>
            )}

            {!loadingIngredients && ingredients.length > 0 && (
              <Box sx={{ display: 'flex', flexDirection: 'column', gap: 1.5 }}>
                {ingredients.map((ing) => (
                  <SearchResultItem
                    key={ing.id}
                    ingredient={ing}
                    onAdd={() => setAddMealOpen(true)}
                  />
                ))}
              </Box>
            )}
          </Box>
        )}

        {/* ── Quick Actions ───────────────────────────────────── */}
        {!searchQuery.trim() && (
          <>
            <Typography variant="subtitle1" fontWeight={600} color="text.secondary" sx={{ mb: 2, textTransform: 'uppercase', letterSpacing: 0.5, fontSize: 12 }}>
              Quick Actions
            </Typography>
            <Grid container spacing={2} sx={{ mb: 4 }}>
              {QUICK_ACTIONS.map((action, i) => (
                <Grid key={i} size={{ xs: 6 }}>
                  <QuickActionCard
                    {...action}
                    onClick={i === 0 ? () => setScannerOpen(true) : () => setAddMealOpen(true)}
                  />
                </Grid>
              ))}
            </Grid>

            {/* ── Barcode Scan Result ─────────────────────────── */}
            {scanLoading && (
              <Box sx={{ display: 'flex', justifyContent: 'center', py: 3, mb: 4 }}>
                <CircularProgress />
              </Box>
            )}

            {!scanLoading && scanResult?.notFound && (
              <Alert
                severity="warning"
                onClose={() => setScanResult(null)}
                sx={{ borderRadius: 2, mb: 4 }}
              >
                Product not found for barcode <strong>{scanResult.barcode}</strong>
              </Alert>
            )}

            {!scanLoading && scanResult?.product && (
              <Paper
                elevation={0}
                sx={{
                  mb: 4,
                  p: 3,
                  borderRadius: 3,
                  border: '2px solid',
                  borderColor: 'primary.main',
                  bgcolor: 'background.paper',
                }}
              >
                <Box sx={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', mb: 2 }}>
                  <Box>
                    <Typography variant="overline" color="primary.main" fontWeight={700}>
                      Product Found
                    </Typography>
                    <Typography variant="h6" fontWeight={800}>
                      {scanResult.product.name}
                    </Typography>
                    <Typography variant="caption" color="text.secondary">
                      Barcode: {scanResult.product.barcode}
                    </Typography>
                  </Box>
                  <IconButton size="small" onClick={() => setScanResult(null)}>
                    <Clear fontSize="small" />
                  </IconButton>
                </Box>

                <Box sx={{ display: 'flex', gap: 1.5, mb: 2.5 }}>
                  <Chip
                    label={`Protein: ${scanResult.product.proteinPer100g}g / 100g`}
                    sx={{ bgcolor: '#FFF9C4', color: '#5D4037', fontWeight: 700 }}
                  />
                  <Chip
                    label={`Carbs: ${scanResult.product.carbsPer100g}g / 100g`}
                    sx={{ bgcolor: '#E8F5E9', color: '#2E7D32', fontWeight: 700 }}
                  />
                </Box>

              </Paper>
            )}

            {/* ── AI Scan Banner ──────────────────────────────── */}
            <Box sx={{ mb: 4 }}>
              <AiScanBanner onLaunch={handleAiScanLaunch} />
            </Box>

            {/* ── Recently Added ──────────────────────────────── */}
            <Box sx={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', mb: 2 }}>
              <Typography variant="h6" fontWeight={700} color="text.primary">
                Recently Added
              </Typography>
              {meals.length > 0 && (
                <Button size="small" color="primary" sx={{ fontWeight: 600 }} onClick={handleClearAll}>
                  Clear All
                </Button>
              )}
            </Box>

            {loading && <MealsSkeleton />}

            {error && (
              <Alert severity="error" sx={{ borderRadius: 2, mb: 2 }}>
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
                  onClick={() => setAddMealOpen(true)}
                >
                  Log Meal
                </Button>
              </Paper>
            )}

            {!loading && !error && meals.length > 0 && (
              <Box sx={{ display: 'flex', flexDirection: 'column', gap: 1.5, mb: 4 }}>
                {meals.map((meal, index) => (
                  <RecentMealItem key={meal.id} meal={meal} index={index} />
                ))}
              </Box>
            )}

            {/* ── Daily Progress ──────────────────────────────── */}
            <Typography variant="subtitle1" fontWeight={600} color="text.secondary" sx={{ mb: 2, textTransform: 'uppercase', letterSpacing: 0.5, fontSize: 12 }}>
              Progress
            </Typography>
            <DailyProgressCard consumed={dailyCalories} goal={calorieGoal} />
          </>
        )}
      </Container>

      {/* ── Dialogs & Snackbar ──────────────────────────────── */}
      <BarcodeScannerDialog
        open={scannerOpen}
        onClose={() => setScannerOpen(false)}
        onDetected={handleBarcodeDetected}
      />

      <AddMealDialog
        open={addMealOpen}
        onClose={() => setAddMealOpen(false)}
        onMealAdded={() => setRefreshKey((k) => k + 1)}
      />

      <AiScanDialog
        open={aiScanOpen}
        onClose={() => setAiScanOpen(false)}
        onMealAdded={() => setRefreshKey((k) => k + 1)}
      />
    </Box>
  );
}
