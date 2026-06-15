import { useEffect, useState } from 'react';
import {
  Alert,
  Autocomplete,
  Box,
  Button,
  Dialog,
  DialogActions,
  DialogContent,
  DialogTitle,
  Divider,
  IconButton,
  List,
  ListItem,
  ListItemText,
  TextField,
  Typography,
} from '@mui/material';
import { Add, Close, Delete } from '@mui/icons-material';
import { useAuth } from '../contexts/AuthContext';
import { getAllIngredients } from '../api/ingredientsApi';
import { addMeal } from '../api/dailyLogApi';

function NutritionRow({ label, value, bold }) {
  return (
    <Box sx={{ display: 'flex', justifyContent: 'space-between' }}>
      <Typography variant="body2" fontWeight={bold ? 700 : 400} color={bold ? 'text.primary' : 'text.secondary'}>
        {label}
      </Typography>
      <Typography variant="body2" fontWeight={bold ? 700 : 500}>
        {value}
      </Typography>
    </Box>
  );
}

export default function AddMealDialog({ open, onClose, onMealAdded }) {
  const { token } = useAuth();

  const [mealName, setMealName]                 = useState('');
  const [addedIngredients, setAddedIngredients] = useState([]);
  const [selected, setSelected]                 = useState(null);
  const [quantityGrams, setQuantityGrams]       = useState('');

  const [allIngredients, setAllIngredients]     = useState([]);
  const [loadingIngredients, setLoadingIngredients] = useState(false);

  const [submitting, setSubmitting]   = useState(false);
  const [submitError, setSubmitError] = useState(null);

  // Fetch all ingredients once when the dialog opens
  useEffect(() => {
    if (!open) return;
    let cancelled = false;
    setLoadingIngredients(true);
    getAllIngredients(token)
      .then(({ data }) => { if (!cancelled) setAllIngredients(data); })
      .catch(() => {})
      .finally(() => { if (!cancelled) setLoadingIngredients(false); });
    return () => { cancelled = true; };
  }, [open, token]);

  const handleAddIngredient = () => {
    const qty = Number(quantityGrams);
    if (!selected || qty <= 0) return;
    setAddedIngredients(prev => [
      ...prev,
      {
        ingredientId: selected.id,
        name:         selected.name,
        quantityGrams: qty,
        proteinG: (selected.proteinPer100g / 100) * qty,
        carbsG:   (selected.carbsPer100g  / 100) * qty,
      },
    ]);
    setSelected(null);
    setQuantityGrams('');
  };

  const handleRemove = (index) =>
    setAddedIngredients(prev => prev.filter((_, i) => i !== index));

  const totalProtein  = addedIngredients.reduce((s, i) => s + i.proteinG, 0);
  const totalCarbs    = addedIngredients.reduce((s, i) => s + i.carbsG,   0);
  const totalCalories = Math.round((totalProtein + totalCarbs) * 4);

  const handleSubmit = async () => {
    setSubmitting(true);
    setSubmitError(null);
    try {
      await addMeal(token, {
        name: mealName.trim(),
        ingredients: addedIngredients.map(i => ({
          ingredientId:  i.ingredientId,
          quantityGrams: i.quantityGrams,
        })),
      });
      onMealAdded();
      handleClose();
    } catch (err) {
      setSubmitError(err.response?.data?.message ?? 'Failed to save meal. Please try again.');
    } finally {
      setSubmitting(false);
    }
  };

  const handleClose = () => {
    if (submitting) return;
    setMealName('');
    setAddedIngredients([]);
    setSelected(null);
    setQuantityGrams('');
    setSubmitError(null);
    onClose();
  };

  const canAddIngredient = selected !== null && Number(quantityGrams) > 0;
  const canSubmit        = mealName.trim().length > 0 && addedIngredients.length > 0 && !submitting;

  return (
    <Dialog
      open={open}
      onClose={handleClose}
      maxWidth="sm"
      fullWidth
      slotProps={{ paper: { sx: { borderRadius: 3 } } }}
    >
      <DialogTitle sx={{ pr: 6, fontWeight: 700 }}>
        Log a Meal
        <IconButton
          size="small"
          onClick={handleClose}
          sx={{ position: 'absolute', right: 12, top: 12 }}
        >
          <Close fontSize="small" />
        </IconButton>
      </DialogTitle>

      <DialogContent dividers sx={{ display: 'flex', flexDirection: 'column', gap: 0 }}>
        {/* Meal name */}
        <TextField
          label="Meal Name"
          value={mealName}
          onChange={(e) => setMealName(e.target.value)}
          fullWidth
          placeholder="e.g. Grilled Chicken Salad"
          autoFocus
          sx={{ mt: 1, mb: 3 }}
        />

        {/* Ingredient picker */}
        <Typography variant="subtitle2" fontWeight={600} sx={{ mb: 1.5 }}>
          Add Ingredients
        </Typography>

        <Box sx={{ display: 'flex', gap: 1, alignItems: 'flex-start', mb: 2 }}>
          <Autocomplete
            sx={{ flex: 1 }}
            options={allIngredients}
            getOptionLabel={(o) => o.name}
            value={selected}
            onChange={(_, v) => setSelected(v)}
            loading={loadingIngredients}
            isOptionEqualToValue={(o, v) => o.id === v.id}
            noOptionsText="No ingredients found"
            renderOption={(props, option) => (
              <Box component="li" {...props} key={option.id}>
                <Box sx={{ flex: 1 }}>
                  <Typography variant="body2" fontWeight={500}>
                    {option.name}
                  </Typography>
                  <Typography variant="caption" color="text.secondary">
                    {option.proteinPer100g}g protein · {option.carbsPer100g}g carbs per 100g
                  </Typography>
                </Box>
              </Box>
            )}
            renderInput={(params) => (
              <TextField
                {...params}
                label="Select ingredient"
                size="small"
              />
            )}
          />

          <TextField
            label="Grams"
            value={quantityGrams}
            onChange={(e) => setQuantityGrams(e.target.value)}
            onKeyDown={(e) => e.key === 'Enter' && handleAddIngredient()}
            type="number"
            size="small"
            sx={{ width: 88 }}
            slotProps={{ htmlInput: { min: 0.1, step: 1 } }}
          />

          <Button
            variant="contained"
            onClick={handleAddIngredient}
            disabled={!canAddIngredient}
            sx={{ height: 40, minWidth: 44, borderRadius: 2, px: 1.5 }}
          >
            <Add />
          </Button>
        </Box>

        {/* Added ingredients list */}
        {addedIngredients.length > 0 && (
          <>
            <Divider sx={{ mb: 2 }} />

            <Typography variant="subtitle2" fontWeight={600} sx={{ mb: 0.5 }}>
              Ingredients ({addedIngredients.length})
            </Typography>

            <List dense disablePadding>
              {addedIngredients.map((ing, i) => (
                <ListItem
                  key={i}
                  disablePadding
                  sx={{ py: 0.75, borderBottom: '1px solid', borderColor: 'divider' }}
                  secondaryAction={
                    <IconButton size="small" edge="end" onClick={() => handleRemove(i)} tabIndex={-1}>
                      <Delete fontSize="small" color="error" />
                    </IconButton>
                  }
                >
                  <ListItemText
                    primary={ing.name}
                    secondary={`${ing.quantityGrams}g · ${ing.proteinG.toFixed(1)}g protein · ${ing.carbsG.toFixed(1)}g carbs`}
                    slotProps={{ primary: { fontWeight: 500 } }}
                  />
                </ListItem>
              ))}
            </List>

            {/* Nutrition summary */}
            <Box sx={{ mt: 2, p: 1.5, borderRadius: 2, bgcolor: 'action.hover', display: 'flex', flexDirection: 'column', gap: 0.5 }}>
              <NutritionRow label="Protein"            value={`${totalProtein.toFixed(1)} g`} />
              <NutritionRow label="Carbs"              value={`${totalCarbs.toFixed(1)} g`} />
              <Divider sx={{ my: 0.5 }} />
              <NutritionRow label="Estimated calories" value={`${totalCalories} kcal`} bold />
            </Box>
          </>
        )}

        {submitError && (
          <Alert severity="error" sx={{ mt: 2, borderRadius: 2 }}>
            {submitError}
          </Alert>
        )}
      </DialogContent>

      <DialogActions sx={{ px: 3, py: 2, gap: 1 }}>
        <Button onClick={handleClose} disabled={submitting}>
          Cancel
        </Button>
        <Button
          variant="contained"
          onClick={handleSubmit}
          disabled={!canSubmit}
          loading={submitting}
          sx={{ borderRadius: 2, fontWeight: 600 }}
        >
          Save Meal
        </Button>
      </DialogActions>
    </Dialog>
  );
}
