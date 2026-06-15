import { Box, Paper, Typography } from '@mui/material';
import { Restaurant } from '@mui/icons-material';

const PROTEIN_GOAL = 120;
const CARBS_GOAL   = 200;

function MacroRow({ label, current, goal, color }) {
  const progress = goal > 0 ? Math.min((current / goal) * 100, 100) : 0;

  return (
    <Box sx={{ mb: 2.5 }}>
      <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 1 }}>
        <Typography
          variant="caption"
          fontWeight={700}
          color="text.secondary"
          sx={{ textTransform: 'uppercase', letterSpacing: 1 }}
        >
          {label}
        </Typography>
        <Typography variant="caption" fontWeight={700} color="text.secondary">
          {Math.round(current)}G / {goal}G
        </Typography>
      </Box>

      <Box sx={{ height: 8, borderRadius: 4, bgcolor: 'grey.100', overflow: 'hidden' }}>
        <Box
          sx={{
            width: `${progress}%`,
            height: '100%',
            bgcolor: color,
            borderRadius: 4,
            transition: 'width 0.5s ease',
          }}
        />
      </Box>
    </Box>
  );
}

function focusLabel(proteinG, carbsG) {
  if (proteinG === 0 && carbsG === 0) return 'No meals logged yet';
  const proteinPct = proteinG / PROTEIN_GOAL;
  const carbsPct   = carbsG   / CARBS_GOAL;
  return proteinPct >= carbsPct ? 'Protein focus day' : 'Carbs focus day';
}

export default function MacrosCard({ proteinG = 0, carbsG = 0 }) {
  return (
    <Paper elevation={0} sx={{ p: 3, borderRadius: 3, border: '1px solid', borderColor: 'divider' }}>
      <Box sx={{ display: 'flex', alignItems: 'flex-start', justifyContent: 'space-between', mb: 0.5 }}>
        <Typography
          variant="caption"
          fontWeight={700}
          color="text.secondary"
          sx={{ textTransform: 'uppercase', letterSpacing: 1 }}
        >
          Macros
        </Typography>
        <Restaurant sx={{ color: 'success.main', fontSize: 22 }} />
      </Box>

      <Typography variant="subtitle1" fontWeight={700} color="text.primary" sx={{ mb: 2.5 }}>
        {focusLabel(proteinG, carbsG)}
      </Typography>

      <MacroRow label="Protein" current={proteinG} goal={PROTEIN_GOAL} color="#4CAF50" />
      <MacroRow label="Carbs"   current={carbsG}   goal={CARBS_GOAL}   color="#FFC107" />
    </Paper>
  );
}
