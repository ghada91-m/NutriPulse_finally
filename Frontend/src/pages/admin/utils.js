export const CLR = {
  primary: '#126d3a',
  primaryDim: '#006030',
  primaryContainer: '#a0f5b4',
  secondary: '#536350',
  secondaryContainer: '#d5e8cf',
  tertiary: '#60622d',
  tertiaryContainer: '#f9fbb7',
  surface: '#f9f9f9',
  surfaceLow: '#f2f4f4',
  surfaceLowest: '#ffffff',
  onSurface: '#2f3334',
  onSurfaceVar: '#5b6061',
  outlineVar: '#afb3b3',
};

export const SIDEBAR_W = 240;

const AVATAR_COLORS = [
  { bg: '#c8e6c9', text: '#126d3a' },
  { bg: '#bbdefb', text: '#1565c0' },
  { bg: '#fce4ec', text: '#ad1457' },
  { bg: '#fff9c4', text: '#f57f17' },
  { bg: '#e1bee7', text: '#6a1b9a' },
];

export function avatarColor(str = '') {
  let h = 0;
  for (const c of str) h = (h * 31 + c.charCodeAt(0)) & 0xffffffff;
  return AVATAR_COLORS[Math.abs(h) % AVATAR_COLORS.length];
}

export function formatTime(isoString) {
  const date = new Date(isoString);
  const now = new Date();
  const isToday =
    date.getDate() === now.getDate() &&
    date.getMonth() === now.getMonth() &&
    date.getFullYear() === now.getFullYear();
  const yesterday = new Date(now);
  yesterday.setDate(now.getDate() - 1);
  const isYesterday =
    date.getDate() === yesterday.getDate() &&
    date.getMonth() === yesterday.getMonth() &&
    date.getFullYear() === yesterday.getFullYear();
  const time = date.toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit', hour12: true });
  if (isToday) return time;
  if (isYesterday) return `Yesterday ${time}`;
  return `${date.toLocaleDateString('en-US', { month: 'short', day: 'numeric' })} ${time}`;
}
