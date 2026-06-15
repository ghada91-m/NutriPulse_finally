import { useRef, useState } from 'react';
import {
  Alert,
  Autocomplete,
  Box,
  Button,
  Chip,
  CircularProgress,
  Dialog,
  DialogContent,
  DialogTitle,
  Divider,
  IconButton,
  TextField,
  Typography,
} from '@mui/material';
import { CameraAlt, CheckCircle, Close, Replay } from '@mui/icons-material';
import { useAuth } from '../contexts/AuthContext';
import { predictFood, correctFood, getAiCategories } from '../api/aiScanApi';
import { searchIngredients } from '../api/foodTrackingApi';
import { addMeal } from '../api/dailyLogApi';

const STEPS = { IDLE: 'idle', PREDICTING: 'predicting', RESULT: 'result', CORRECTING: 'correcting', ADDING: 'adding', DONE: 'done' };

export default function AiScanDialog({ open, onClose, onMealAdded }) {
  const { token } = useAuth();
  const fileInputRef = useRef(null);

  const [step, setStep] = useState(STEPS.IDLE);
  const [imageFile, setImageFile] = useState(null);
  const [imagePreview, setImagePreview] = useState(null);
  const [prediction, setPrediction] = useState(null);   // { food, calories, protein, carbs, fat }
  const [grams, setGrams] = useState('100');
  const [error, setError] = useState(null);

  // correction state
  const [categories, setCategories] = useState([]);
  const [correctionLabel, setCorrectionLabel] = useState(null);
  const [correcting, setCorrecting] = useState(false);

  const reset = () => {
    setStep(STEPS.IDLE);
    setImageFile(null);
    setImagePreview(null);
    setPrediction(null);
    setGrams('100');
    setError(null);
    setCategories([]);
    setCorrectionLabel(null);
  };

  const handleClose = () => { reset(); onClose(); };

  const handleImageChange = async (e) => {
    const file = e.target.files?.[0];
    if (!file) return;
    setImageFile(file);
    setImagePreview(URL.createObjectURL(file));
    setError(null);
    setStep(STEPS.PREDICTING);

    try {
      const { data } = await predictFood(file);
      if (data.status === 'success' || data.status === 'nutrition_missing') {
        setPrediction({
          food: data.food,
          source: data.source,
          calories: data.calories ?? null,
          protein: data.protein ?? null,
          carbs: data.carbs ?? null,
          fat: data.fat ?? null,
        });
        setStep(STEPS.RESULT);
      } else {
        setError(data.message ?? 'AI could not identify the food.');
        setStep(STEPS.IDLE);
      }
    } catch {
      setError('Could not reach the AI server. Try again.');
      setStep(STEPS.IDLE);
    }
    // reset file input so the same image can be re-selected
    e.target.value = '';
  };

  const handleAddMeal = async () => {
    setStep(STEPS.ADDING);
    setError(null);
    const gramsNum = Math.max(1, Number(grams) || 100);

    try {
      // Search the NutriPulse ingredient DB using the backend ?q= filter
      const foodName = prediction.food.replace(/_/g, ' ');
      const { data: matches } = await searchIngredients(token, foodName);
      const list = Array.isArray(matches) ? matches : [];

      // Prefer exact name match, otherwise take the first result
      const match =
        list.find((ing) => ing.name.toLowerCase() === foodName.toLowerCase()) ??
        list[0] ??
        null;

      if (match) {
        await addMeal(token, {
          name: match.name,
          ingredients: [{ ingredientId: match.id, quantityGrams: gramsNum }],
        });
        setStep(STEPS.DONE);
        onMealAdded?.();
      } else {
        setError(`"${foodName}" is not in the ingredient database yet. You can log it manually.`);
        setStep(STEPS.RESULT);
      }
    } catch {
      setError('Failed to save meal. Please try again.');
      setStep(STEPS.RESULT);
    }
  };

  const handleOpenCorrection = async () => {
    if (categories.length === 0) {
      try {
        const { data } = await getAiCategories();
        setCategories(data.categories ?? []);
      } catch {
        setCategories([]);
      }
    }
    setStep(STEPS.CORRECTING);
  };

  const handleSubmitCorrection = async () => {
    if (!correctionLabel || !imageFile) return;
    setCorrecting(true);
    setError(null);
    try {
      await correctFood(imageFile, correctionLabel);
      // Re-predict with the corrected label treated as the result
      setPrediction((prev) => ({ ...prev, food: correctionLabel }));
      setCorrectionLabel(null);
      setStep(STEPS.RESULT);
    } catch {
      setError('Could not save correction. Try again.');
    } finally {
      setCorrecting(false);
    }
  };

  const displayFood = prediction?.food?.replace(/_/g, ' ') ?? '';
  const gramsNum = Math.max(1, Number(grams) || 100);
  const factor = gramsNum / 100;

  return (
    <Dialog open={open} onClose={handleClose} maxWidth="xs" fullWidth slotProps={{ paper: { sx: { borderRadius: 3 } } }}>
      <DialogTitle sx={{ pr: 6, fontWeight: 700 }}>
        AI Food Scanner
        <IconButton size="small" onClick={handleClose} sx={{ position: 'absolute', right: 12, top: 12 }}>
          <Close fontSize="small" />
        </IconButton>
      </DialogTitle>

      <DialogContent sx={{ display: 'flex', flexDirection: 'column', gap: 2, pb: 3 }}>

        {/* ── Image preview / capture area ── */}
        <Box
          onClick={() => step === STEPS.IDLE && fileInputRef.current?.click()}
          sx={{
            position: 'relative',
            width: '100%',
            height: 200,
            borderRadius: 2,
            border: '2px dashed',
            borderColor: step === STEPS.IDLE ? 'primary.main' : 'transparent',
            bgcolor: 'action.hover',
            overflow: 'hidden',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            cursor: step === STEPS.IDLE ? 'pointer' : 'default',
          }}
        >
          {imagePreview ? (
            <Box
              component="img"
              src={imagePreview}
              alt="captured"
              sx={{ width: '100%', height: '100%', objectFit: 'cover' }}
            />
          ) : (
            <Box sx={{ textAlign: 'center', color: 'text.secondary' }}>
              <CameraAlt sx={{ fontSize: 48, mb: 1, color: 'primary.main' }} />
              <Typography variant="body2">Tap to take a photo</Typography>
            </Box>
          )}

          {step === STEPS.PREDICTING && (
            <Box
              sx={{
                position: 'absolute', inset: 0,
                bgcolor: 'rgba(0,0,0,0.5)',
                display: 'flex', alignItems: 'center', justifyContent: 'center',
              }}
            >
              <CircularProgress sx={{ color: '#fff' }} />
            </Box>
          )}
        </Box>

        {/* Hidden file input — capture="environment" opens rear camera on mobile */}
        <input
          ref={fileInputRef}
          type="file"
          accept="image/*"
          capture="environment"
          style={{ display: 'none' }}
          onChange={handleImageChange}
        />

        {/* ── Error ── */}
        {error && <Alert severity="error" sx={{ borderRadius: 2 }}>{error}</Alert>}

        {/* ── Result ── */}
        {step === STEPS.RESULT && prediction && (
          <>
            <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
              <Typography variant="h6" fontWeight={700} sx={{ textTransform: 'capitalize', flex: 1 }}>
                {displayFood}
              </Typography>
              {prediction.source === 'memory' && (
                <Chip label="From memory" size="small" color="secondary" variant="outlined" />
              )}
            </Box>

            {prediction.calories !== null ? (
              <Box sx={{ display: 'flex', flexDirection: 'column', gap: 0.75, p: 1.5, borderRadius: 2, bgcolor: 'action.hover' }}>
                <Typography variant="caption" color="text.secondary" fontWeight={600}>Per 100 g</Typography>
                <Box sx={{ display: 'flex', gap: 1, flexWrap: 'wrap' }}>
                  <Chip label={`${prediction.calories} kcal`} size="small" sx={{ bgcolor: '#FFF9C4', color: '#5D4037', fontWeight: 700 }} />
                  <Chip label={`Protein ${prediction.protein}g`} size="small" sx={{ bgcolor: '#E3F2FD', color: '#1565C0', fontWeight: 700 }} />
                  <Chip label={`Carbs ${prediction.carbs}g`} size="small" sx={{ bgcolor: '#E8F5E9', color: '#2E7D32', fontWeight: 700 }} />
                  <Chip label={`Fat ${prediction.fat}g`} size="small" sx={{ bgcolor: '#FBE9E7', color: '#BF360C', fontWeight: 700 }} />
                </Box>

                <Divider sx={{ my: 0.5 }} />

                <Box sx={{ display: 'flex', gap: 1, alignItems: 'center' }}>
                  <TextField
                    label="Grams"
                    value={grams}
                    onChange={(e) => setGrams(e.target.value)}
                    type="number"
                    size="small"
                    sx={{ width: 90 }}
                    slotProps={{ htmlInput: { min: 1, step: 10 } }}
                  />
                  <Box sx={{ flex: 1 }}>
                    <Typography variant="caption" color="text.secondary">Estimated total</Typography>
                    <Typography variant="body2" fontWeight={700}>
                      {Math.round(prediction.calories * factor)} kcal
                    </Typography>
                  </Box>
                </Box>
              </Box>
            ) : (
              <Alert severity="warning" sx={{ borderRadius: 2 }}>
                Nutrition data not available for this food.
              </Alert>
            )}

            <Box sx={{ display: 'flex', gap: 1 }}>
              <Button
                variant="contained"
                fullWidth
                onClick={handleAddMeal}
                disabled={prediction.calories === null}
                sx={{ borderRadius: 2, fontWeight: 600 }}
              >
                Add to Meal Log
              </Button>
              <Button
                variant="outlined"
                size="small"
                onClick={handleOpenCorrection}
                sx={{ borderRadius: 2, whiteSpace: 'nowrap' }}
              >
                Wrong food?
              </Button>
            </Box>

            <Button
              startIcon={<Replay />}
              size="small"
              onClick={() => { reset(); }}
              sx={{ alignSelf: 'center', color: 'text.secondary' }}
            >
              Scan again
            </Button>
          </>
        )}

        {/* ── Correction ── */}
        {step === STEPS.CORRECTING && (
          <>
            <Typography variant="body2" color="text.secondary">
              Select the correct food so the AI can learn from this photo.
            </Typography>
            <Autocomplete
              options={categories}
              getOptionLabel={(o) => o.replace(/_/g, ' ')}
              value={correctionLabel}
              onChange={(_, v) => setCorrectionLabel(v)}
              renderInput={(params) => <TextField {...params} label="Correct food" size="small" />}
            />
            <Box sx={{ display: 'flex', gap: 1 }}>
              <Button
                variant="contained"
                fullWidth
                onClick={handleSubmitCorrection}
                disabled={!correctionLabel || correcting}
                loading={correcting}
                sx={{ borderRadius: 2, fontWeight: 600 }}
              >
                Submit Correction
              </Button>
              <Button variant="outlined" onClick={() => setStep(STEPS.RESULT)} sx={{ borderRadius: 2 }}>
                Cancel
              </Button>
            </Box>
          </>
        )}

        {/* ── Adding ── */}
        {step === STEPS.ADDING && (
          <Box sx={{ display: 'flex', justifyContent: 'center', py: 2 }}>
            <CircularProgress />
          </Box>
        )}

        {/* ── Done ── */}
        {step === STEPS.DONE && (
          <Box sx={{ textAlign: 'center', py: 2 }}>
            <CheckCircle sx={{ fontSize: 56, color: 'success.main', mb: 1 }} />
            <Typography variant="h6" fontWeight={700}>Meal logged!</Typography>
            <Typography variant="body2" color="text.secondary" sx={{ mb: 2 }}>
              {displayFood} has been added to today&apos;s log.
            </Typography>
            <Box sx={{ display: 'flex', gap: 1, justifyContent: 'center' }}>
              <Button variant="outlined" onClick={reset} sx={{ borderRadius: 2 }}>
                Scan another
              </Button>
              <Button variant="contained" onClick={handleClose} sx={{ borderRadius: 2, fontWeight: 600 }}>
                Done
              </Button>
            </Box>
          </Box>
        )}

        {/* ── Idle CTA ── */}
        {step === STEPS.IDLE && (
          <Button
            variant="contained"
            fullWidth
            startIcon={<CameraAlt />}
            onClick={() => fileInputRef.current?.click()}
            sx={{ borderRadius: 2, fontWeight: 600 }}
          >
            Take Photo
          </Button>
        )}
      </DialogContent>
    </Dialog>
  );
}
