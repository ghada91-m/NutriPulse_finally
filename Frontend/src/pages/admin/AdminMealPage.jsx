import { useState, useEffect, useCallback } from 'react';
import {
  Alert,
  Autocomplete,
  Avatar,
  Box,
  Button,
  CircularProgress,
  Dialog,
  DialogActions,
  DialogContent,
  DialogTitle,
  Divider,
  IconButton,
  Paper,
  TextField,
  Tooltip,
  Typography,
  useMediaQuery,
  useTheme,
} from '@mui/material';
import { Add, ArrowBack, DeleteRounded, Edit, Restaurant } from '@mui/icons-material';
import {
  getUsers,
  getUserMeals,
  updateAdminMeal,
  deleteAdminMeal,
  getAdminIngredients,
} from '../../api/adminApi';
import { CLR, avatarColor } from './utils';

/* ─────────────────────────────────────────
 * Edit Meal Dialog
 * ───────────────────────────────────────── */
function EditMealDialog({ meal, open, onClose, onSaved }) {
  const [name, setName] = useState('');
  const [ingredients, setIngredients] = useState([]);
  const [allIngredients, setAllIngredients] = useState([]);
  const [addItem, setAddItem] = useState(null);
  const [addQty, setAddQty] = useState('');
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState('');
  const [loadingIngredients, setLoadingIngredients] = useState(false);

  useEffect(() => {
    if (!open) return;
    setName(meal?.name ?? '');
    setIngredients(
      meal?.ingredients?.map((i) => ({
        ingredientId: i.ingredientId,
        ingredientName: i.ingredientName,
        quantityGrams: String(i.quantityGrams),
      })) ?? []
    );
    setAddItem(null);
    setAddQty('');
    setError('');

    if (allIngredients.length === 0) {
      setLoadingIngredients(true);
      getAdminIngredients()
        .then((res) => setAllIngredients(res.data))
        .catch(() => {})
        .finally(() => setLoadingIngredients(false));
    }
  }, [open, meal]);

  const handleQtyChange = (idx, val) =>
    setIngredients((prev) => prev.map((it, i) => (i === idx ? { ...it, quantityGrams: val } : it)));

  const handleRemove = (idx) =>
    setIngredients((prev) => prev.filter((_, i) => i !== idx));

  const handleAddIngredient = () => {
    if (!addItem || !addQty || Number(addQty) <= 0) return;
    setIngredients((prev) => [
      ...prev,
      { ingredientId: addItem.id, ingredientName: addItem.name, quantityGrams: addQty },
    ]);
    setAddItem(null);
    setAddQty('');
  };

  const handleSave = async () => {
    if (!meal) return;
    setSaving(true);
    setError('');
    try {
      await updateAdminMeal(meal.id, {
        name,
        ingredients: ingredients.map((i) => ({
          ingredientId: i.ingredientId,
          quantityGrams: Number(i.quantityGrams),
        })),
      });
      onSaved();
    } catch (err) {
      const data = err?.response?.data;
      setError(data?.message || 'Failed to save changes.');
    } finally {
      setSaving(false);
    }
  };

  return (
    <Dialog open={open} onClose={saving ? undefined : onClose} maxWidth="sm" fullWidth>
      <DialogTitle fontWeight={800}>Edit Meal</DialogTitle>
      <DialogContent sx={{ display: 'flex', flexDirection: 'column', gap: 2.5, pt: '16px !important' }}>
        {error && <Alert severity="error">{error}</Alert>}

        <TextField
          label="Meal Name"
          value={name}
          onChange={(e) => setName(e.target.value)}
          size="small"
          fullWidth
          required
        />

        <Box>
          <Typography
            variant="caption"
            sx={{ color: CLR.onSurfaceVar, fontWeight: 600, textTransform: 'uppercase', letterSpacing: 0.8 }}
          >
            Ingredients
          </Typography>
          {ingredients.length === 0 ? (
            <Typography variant="body2" color="text.secondary" sx={{ mt: 0.5 }}>
              No ingredients. Add one below.
            </Typography>
          ) : (
            <Box sx={{ mt: 1, display: 'flex', flexDirection: 'column', gap: 1 }}>
              {ingredients.map((ing, idx) => (
                <Box key={idx} sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                  <Typography variant="body2" sx={{ flex: 1, color: CLR.onSurface }} noWrap>
                    {ing.ingredientName}
                  </Typography>
                  <TextField
                    type="number"
                    size="small"
                    label="g"
                    value={ing.quantityGrams}
                    onChange={(e) => handleQtyChange(idx, e.target.value)}
                    sx={{ width: 100 }}
                    inputProps={{ min: 0.1, max: 10000, step: 0.1 }}
                  />
                  <Tooltip title="Remove">
                    <IconButton size="small" onClick={() => handleRemove(idx)} sx={{ color: 'error.main' }}>
                      <DeleteRounded fontSize="small" />
                    </IconButton>
                  </Tooltip>
                </Box>
              ))}
            </Box>
          )}
        </Box>

        <Divider />

        <Box>
          <Typography
            variant="caption"
            sx={{ color: CLR.onSurfaceVar, fontWeight: 600, textTransform: 'uppercase', letterSpacing: 0.8 }}
          >
            Add Ingredient
          </Typography>
          <Box sx={{ display: 'flex', gap: 1, mt: 1 }}>
            <Autocomplete
              size="small"
              sx={{ flex: 1 }}
              options={allIngredients}
              getOptionLabel={(o) => o.name}
              value={addItem}
              onChange={(_, val) => setAddItem(val)}
              loading={loadingIngredients}
              renderInput={(params) => <TextField {...params} label="Search ingredient" />}
            />
            <TextField
              type="number"
              size="small"
              label="g"
              value={addQty}
              onChange={(e) => setAddQty(e.target.value)}
              sx={{ width: 100 }}
              inputProps={{ min: 0.1, max: 10000, step: 0.1 }}
            />
            <Tooltip title="Add to meal">
              <span>
                <Button
                  variant="contained"
                  onClick={handleAddIngredient}
                  disabled={!addItem || !addQty || Number(addQty) <= 0}
                  sx={{
                    bgcolor: CLR.primary,
                    '&:hover': { bgcolor: CLR.primaryDim },
                    minWidth: 44,
                    px: 1,
                    height: 40,
                  }}
                >
                  <Add />
                </Button>
              </span>
            </Tooltip>
          </Box>
        </Box>
      </DialogContent>
      <DialogActions sx={{ px: 3, pb: 2, gap: 1 }}>
        <Button onClick={onClose} disabled={saving} sx={{ color: CLR.onSurfaceVar }}>
          Cancel
        </Button>
        <Button
          variant="contained"
          onClick={handleSave}
          disabled={saving || !name.trim() || ingredients.length === 0}
          sx={{ bgcolor: CLR.primary, '&:hover': { bgcolor: CLR.primaryDim }, minWidth: 90 }}
        >
          {saving ? <CircularProgress size={18} color="inherit" /> : 'Save'}
        </Button>
      </DialogActions>
    </Dialog>
  );
}

/* ─────────────────────────────────────────
 * Delete Meal Confirm Dialog
 * ───────────────────────────────────────── */
function DeleteMealDialog({ meal, open, onClose, onConfirm, loading }) {
  return (
    <Dialog open={open} onClose={loading ? undefined : onClose} maxWidth="xs" fullWidth>
      <DialogTitle fontWeight={800}>Delete Meal</DialogTitle>
      <DialogContent>
        <Typography variant="body2">
          Are you sure you want to delete <strong>{meal?.name}</strong>? This cannot be undone.
        </Typography>
      </DialogContent>
      <DialogActions sx={{ px: 3, pb: 2, gap: 1 }}>
        <Button onClick={onClose} disabled={loading} sx={{ color: CLR.onSurfaceVar }}>
          Cancel
        </Button>
        <Button variant="contained" color="error" onClick={onConfirm} disabled={loading} sx={{ minWidth: 90 }}>
          {loading ? <CircularProgress size={18} color="inherit" /> : 'Delete'}
        </Button>
      </DialogActions>
    </Dialog>
  );
}

/* ─────────────────────────────────────────
 * Meal Card
 * ───────────────────────────────────────── */
function MealCard({ meal, onEdit, onDelete }) {
  const cals = ((meal.totalProteinG + meal.totalCarbsG) * 4).toFixed(0);
  return (
    <Paper
      elevation={0}
      sx={{
        borderRadius: 2,
        border: `1px solid ${CLR.outlineVar}40`,
        p: 2,
        display: 'flex',
        alignItems: 'center',
        gap: 2,
        bgcolor: CLR.surfaceLowest,
        transition: 'box-shadow 0.15s',
        '&:hover': { boxShadow: '0 2px 12px rgba(18,109,58,0.08)' },
      }}
    >
      <Box
        sx={{
          width: 44,
          height: 44,
          borderRadius: 2,
          bgcolor: '#e8f5e9',
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          flexShrink: 0,
        }}
      >
        <Restaurant sx={{ color: CLR.primary, fontSize: 22 }} />
      </Box>
      <Box sx={{ flex: 1, minWidth: 0 }}>
        <Typography variant="body2" fontWeight={700} sx={{ color: CLR.onSurface }} noWrap>
          {meal.name}
        </Typography>
        <Typography variant="caption" sx={{ color: CLR.onSurfaceVar }}>
          P: {meal.totalProteinG.toFixed(1)}g · C: {meal.totalCarbsG.toFixed(1)}g · ~{cals} kcal
        </Typography>
        {meal.ingredients?.length > 0 && (
          <Typography variant="caption" sx={{ color: CLR.outlineVar, display: 'block' }} noWrap>
            {meal.ingredients.map((i) => `${i.ingredientName} (${i.quantityGrams}g)`).join(', ')}
          </Typography>
        )}
      </Box>
      <Box sx={{ display: 'flex', gap: 0.5, flexShrink: 0 }}>
        <Tooltip title="Edit meal">
          <IconButton
            size="small"
            onClick={() => onEdit(meal)}
            sx={{ color: CLR.outlineVar, '&:hover': { color: CLR.primary } }}
          >
            <Edit fontSize="small" />
          </IconButton>
        </Tooltip>
        <Tooltip title="Delete meal">
          <IconButton
            size="small"
            onClick={() => onDelete(meal)}
            sx={{ color: CLR.outlineVar, '&:hover': { color: 'error.main' } }}
          >
            <DeleteRounded fontSize="small" />
          </IconButton>
        </Tooltip>
      </Box>
    </Paper>
  );
}

/* ─────────────────────────────────────────
 * Page
 * ───────────────────────────────────────── */
export default function AdminMealPage() {
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('md'));

  const today = new Date().toISOString().split('T')[0];

  const [users, setUsers] = useState([]);
  const [usersLoading, setUsersLoading] = useState(true);
  const [selectedUser, setSelectedUser] = useState(null);

  const [date, setDate] = useState(today);
  const [meals, setMeals] = useState([]);
  const [mealsLoading, setMealsLoading] = useState(false);

  const [editTarget, setEditTarget] = useState(null);
  const [deleteTarget, setDeleteTarget] = useState(null);
  const [deleteLoading, setDeleteLoading] = useState(false);

  useEffect(() => {
    getUsers()
      .then((res) => setUsers(res.data.users))
      .catch(() => {})
      .finally(() => setUsersLoading(false));
  }, []);

  const fetchMeals = useCallback(async () => {
    if (!selectedUser) return;
    setMealsLoading(true);
    try {
      const { data } = await getUserMeals(selectedUser.id, date);
      setMeals(data);
    } catch {
      setMeals([]);
    } finally {
      setMealsLoading(false);
    }
  }, [selectedUser, date]);

  useEffect(() => {
    fetchMeals();
  }, [fetchMeals]);

  const handleSelectUser = (user) => {
    setSelectedUser(user);
    setMeals([]);
  };

  const handleDeleteConfirm = async () => {
    if (!deleteTarget) return;
    setDeleteLoading(true);
    try {
      await deleteAdminMeal(deleteTarget.id);
      setMeals((prev) => prev.filter((m) => m.id !== deleteTarget.id));
      setDeleteTarget(null);
    } catch {
      // keep dialog open so admin can retry
    } finally {
      setDeleteLoading(false);
    }
  };

  const handleEditSaved = () => {
    setEditTarget(null);
    fetchMeals();
  };

  const showList = !isMobile || !selectedUser;
  const showPanel = !isMobile || !!selectedUser;

  return (
    <Box sx={{ display: 'flex', flex: 1, overflow: 'hidden' }}>

      {/* ── Left: user list ── */}
      {showList && (
        <Box
          sx={{
            width: { xs: '100%', md: 300 },
            flexShrink: 0,
            borderRight: { md: `1px solid ${CLR.outlineVar}26` },
            display: 'flex',
            flexDirection: 'column',
            bgcolor: CLR.surfaceLowest,
            overflow: 'hidden',
          }}
        >
          <Box
            sx={{
              px: 2.5,
              py: 2,
              borderBottom: `1px solid ${CLR.outlineVar}26`,
              flexShrink: 0,
            }}
          >
            <Typography variant="subtitle2" fontWeight={800} sx={{ color: CLR.onSurface }}>
              Users
            </Typography>
          </Box>

          <Box sx={{ overflowY: 'auto', flex: 1 }}>
            {usersLoading ? (
              <Box sx={{ p: 4, display: 'flex', justifyContent: 'center' }}>
                <CircularProgress size={24} sx={{ color: CLR.primary }} />
              </Box>
            ) : users.length === 0 ? (
              <Box sx={{ p: 5, textAlign: 'center' }}>
                <Typography variant="body2" color="text.secondary">
                  No users found.
                </Typography>
              </Box>
            ) : (
              users.map((user) => {
                const { bg, text } = avatarColor(user.id);
                const isActive = user.id === selectedUser?.id;
                return (
                  <Box
                    key={user.id}
                    onClick={() => handleSelectUser(user)}
                    sx={{
                      display: 'flex',
                      alignItems: 'center',
                      gap: 1.5,
                      px: 2.5,
                      py: 1.75,
                      cursor: 'pointer',
                      borderRight: isActive ? `3px solid ${CLR.primary}` : '3px solid transparent',
                      bgcolor: isActive ? '#e8f5e9' : 'transparent',
                      transition: 'all 0.15s',
                      '&:hover': { bgcolor: isActive ? '#e8f5e9' : CLR.surfaceLow },
                    }}
                  >
                    <Avatar
                      sx={{
                        width: 42,
                        height: 42,
                        bgcolor: bg,
                        color: text,
                        fontWeight: 700,
                        fontSize: 13,
                        flexShrink: 0,
                      }}
                    >
                      {user.userName?.slice(0, 2).toUpperCase()}
                    </Avatar>
                    <Box sx={{ flex: 1, minWidth: 0 }}>
                      <Typography
                        variant="body2"
                        fontWeight={700}
                        noWrap
                        sx={{ color: CLR.onSurface }}
                      >
                        {user.userName}
                      </Typography>
                      <Typography variant="caption" sx={{ color: CLR.onSurfaceVar }} noWrap>
                        {user.email}
                      </Typography>
                    </Box>
                  </Box>
                );
              })
            )}
          </Box>
        </Box>
      )}

      {/* ── Right: meal panel ── */}
      {showPanel && (
        <Box sx={{ flex: 1, display: 'flex', flexDirection: 'column', overflow: 'hidden' }}>
          {!selectedUser ? (
            <Box
              sx={{
                flex: 1,
                display: 'flex',
                flexDirection: 'column',
                alignItems: 'center',
                justifyContent: 'center',
                gap: 1.5,
              }}
            >
              <Restaurant sx={{ fontSize: 56, color: 'action.disabled' }} />
              <Typography variant="body1" fontWeight={600} color="text.secondary">
                Select a user
              </Typography>
              <Typography variant="body2" color="text.disabled">
                Choose a user from the list to manage their meals.
              </Typography>
            </Box>
          ) : (
            <>
              {/* User header + date picker */}
              <Box
                sx={{
                  px: 2.5,
                  py: 1.5,
                  borderBottom: `1px solid ${CLR.outlineVar}26`,
                  bgcolor: CLR.surfaceLowest,
                  display: 'flex',
                  alignItems: 'center',
                  gap: 1.5,
                  flexShrink: 0,
                }}
              >
                {isMobile && (
                  <IconButton size="small" onClick={() => setSelectedUser(null)} sx={{ mr: 0.5 }}>
                    <ArrowBack fontSize="small" />
                  </IconButton>
                )}
                {(() => {
                  const { bg, text } = avatarColor(selectedUser.id);
                  return (
                    <Avatar
                      sx={{
                        width: 36,
                        height: 36,
                        bgcolor: bg,
                        color: text,
                        fontWeight: 700,
                        fontSize: 13,
                      }}
                    >
                      {selectedUser.userName?.slice(0, 2).toUpperCase()}
                    </Avatar>
                  );
                })()}
                <Box sx={{ flex: 1, minWidth: 0 }}>
                  <Typography variant="body2" fontWeight={700} sx={{ color: CLR.onSurface }}>
                    {selectedUser.userName}
                  </Typography>
                  <Typography variant="caption" sx={{ color: CLR.onSurfaceVar }}>
                    {selectedUser.email}
                  </Typography>
                </Box>
                <TextField
                  type="date"
                  size="small"
                  value={date}
                  onChange={(e) => setDate(e.target.value)}
                  sx={{ width: 165, flexShrink: 0 }}
                  inputProps={{ max: today }}
                />
              </Box>

              {/* Meal list */}
              <Box
                sx={{
                  flex: 1,
                  overflowY: 'auto',
                  p: 2.5,
                  display: 'flex',
                  flexDirection: 'column',
                  gap: 1.5,
                }}
              >
                {mealsLoading ? (
                  <Box
                    sx={{ flex: 1, display: 'flex', alignItems: 'center', justifyContent: 'center' }}
                  >
                    <CircularProgress size={28} sx={{ color: CLR.primary }} />
                  </Box>
                ) : meals.length === 0 ? (
                  <Box
                    sx={{
                      flex: 1,
                      display: 'flex',
                      flexDirection: 'column',
                      alignItems: 'center',
                      justifyContent: 'center',
                      gap: 1,
                    }}
                  >
                    <Restaurant sx={{ fontSize: 40, color: 'action.disabled' }} />
                    <Typography variant="body2" color="text.secondary">
                      No meals logged for this date.
                    </Typography>
                  </Box>
                ) : (
                  meals.map((meal) => (
                    <MealCard
                      key={meal.id}
                      meal={meal}
                      onEdit={setEditTarget}
                      onDelete={setDeleteTarget}
                    />
                  ))
                )}
              </Box>
            </>
          )}
        </Box>
      )}

      <EditMealDialog
        meal={editTarget}
        open={!!editTarget}
        onClose={() => setEditTarget(null)}
        onSaved={handleEditSaved}
      />
      <DeleteMealDialog
        meal={deleteTarget}
        open={!!deleteTarget}
        onClose={() => !deleteLoading && setDeleteTarget(null)}
        onConfirm={handleDeleteConfirm}
        loading={deleteLoading}
      />
    </Box>
  );
}
