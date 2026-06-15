import { useState, useEffect, useRef, useCallback } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  Alert,
  Avatar,
  Box,
  Button,
  CircularProgress,
  Dialog,
  DialogActions,
  DialogContent,
  DialogTitle,
  Divider,
  Drawer,
  FormControl,
  IconButton,
  InputLabel,
  List,
  ListItemButton,
  ListItemIcon,
  ListItemText,
  MenuItem,
  Paper,
  Select as MuiSelect,
  TextField,
  Tooltip,
  Typography,
  useMediaQuery,
  useTheme,
} from '@mui/material';
import {
  ArrowBack,
  DashboardRounded,
  DeleteRounded,
  Edit,
  Logout,
  Menu as MenuIcon,
  PeopleAlt,
  Send,
  SupportAgent,
} from '@mui/icons-material';
import { PieChart, Pie, Cell, Tooltip as ChartTooltip, Legend, ResponsiveContainer } from 'recharts';
import {
  getUserCount,
  getGoalDistribution,
  getGenderDistribution,
  getUsers,
  updateUser,
  deleteUser,
  getConversations,
  getConversation,
  sendAdminMessage,
} from '../api/adminApi';
import { useAuth } from '../contexts/AuthContext';

/* ─────────────────────────────────────────
 * Design tokens
 * ───────────────────────────────────────── */
const CLR = {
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

const SIDEBAR_W = 240;

const NAV_ITEMS = [
  { label: 'Overview', icon: <DashboardRounded fontSize="small" />, path: '/admin' },
  { label: 'Support Chat', icon: <SupportAgent fontSize="small" />, path: '/admin/chat' },
];

function formatTime(isoString) {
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

const AVATAR_COLORS = [
  { bg: '#c8e6c9', text: '#126d3a' },
  { bg: '#bbdefb', text: '#1565c0' },
  { bg: '#fce4ec', text: '#ad1457' },
  { bg: '#fff9c4', text: '#f57f17' },
  { bg: '#e1bee7', text: '#6a1b9a' },
];

function avatarColor(str = '') {
  let h = 0;
  for (const c of str) h = (h * 31 + c.charCodeAt(0)) & 0xffffffff;
  return AVATAR_COLORS[Math.abs(h) % AVATAR_COLORS.length];
}

/* ─────────────────────────────────────────
 * Edit User Dialog
 * ───────────────────────────────────────── */
function EditUserDialog({ user, open, onClose, onSaved }) {
  const [form, setForm] = useState({
    userName: '', email: '', age: '', gender: '', goal: '', weightKg: '', heightCm: '',
  });
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState('');

  useEffect(() => {
    if (user) {
      setForm({
        userName: user.userName ?? '',
        email: user.email ?? '',
        age: user.age ?? '',
        gender: user.gender ?? '',
        goal: user.goal ?? '',
        weightKg: user.weightKg ?? '',
        heightCm: user.heightCm ?? '',
      });
      setError('');
    }
  }, [user]);

  const set = (field) => (e) => setForm((f) => ({ ...f, [field]: e.target.value }));

  const handleSave = async () => {
    setSaving(true);
    setError('');
    try {
      await updateUser(user.id, {
        userName: form.userName,
        email: form.email,
        age: Number(form.age) || 0,
        gender: form.gender || null,
        goal: form.goal || null,
        weightKg: form.weightKg !== '' ? Number(form.weightKg) : null,
        heightCm: form.heightCm !== '' ? Number(form.heightCm) : null,
      });
      onSaved();
    } catch (err) {
      const data = err?.response?.data;
      const msg =
        data?.message ||
        (Array.isArray(data?.errors) ? data.errors.join(', ') : null) ||
        'Failed to save changes.';
      setError(msg);
    } finally {
      setSaving(false);
    }
  };

  return (
    <Dialog open={open} onClose={saving ? undefined : onClose} maxWidth="sm" fullWidth>
      <DialogTitle fontWeight={800}>Edit User</DialogTitle>
      <DialogContent sx={{ display: 'flex', flexDirection: 'column', gap: 2, pt: '16px !important' }}>
        {error && <Alert severity="error">{error}</Alert>}
        <Box sx={{ display: 'flex', gap: 2 }}>
          <TextField
            label="Username" value={form.userName} onChange={set('userName')}
            size="small" fullWidth required
          />
          <TextField
            label="Email" type="email" value={form.email} onChange={set('email')}
            size="small" fullWidth required
          />
        </Box>
        <TextField
          label="Age" type="number" value={form.age} onChange={set('age')}
          size="small" inputProps={{ min: 0, max: 150 }}
        />
        <Box sx={{ display: 'flex', gap: 2 }}>
          <FormControl size="small" fullWidth>
            <InputLabel>Gender</InputLabel>
            <MuiSelect label="Gender" value={form.gender} onChange={set('gender')}>
              <MenuItem value=""><em>Not set</em></MenuItem>
              <MenuItem value="Male">Male</MenuItem>
              <MenuItem value="Female">Female</MenuItem>
            </MuiSelect>
          </FormControl>
          <FormControl size="small" fullWidth>
            <InputLabel>Goal</InputLabel>
            <MuiSelect label="Goal" value={form.goal} onChange={set('goal')}>
              <MenuItem value=""><em>Not set</em></MenuItem>
              <MenuItem value="WeightLoss">Weight Loss</MenuItem>
              <MenuItem value="Maintenance">Maintenance</MenuItem>
              <MenuItem value="WeightGain">Weight Gain</MenuItem>
            </MuiSelect>
          </FormControl>
        </Box>
        <Box sx={{ display: 'flex', gap: 2 }}>
          <TextField
            label="Weight (kg)" type="number" value={form.weightKg} onChange={set('weightKg')}
            size="small" fullWidth inputProps={{ min: 1, max: 500, step: 0.1 }}
          />
          <TextField
            label="Height (cm)" type="number" value={form.heightCm} onChange={set('heightCm')}
            size="small" fullWidth inputProps={{ min: 1, max: 300, step: 0.1 }}
          />
        </Box>
      </DialogContent>
      <DialogActions sx={{ px: 3, pb: 2, gap: 1 }}>
        <Button onClick={onClose} disabled={saving} sx={{ color: CLR.onSurfaceVar }}>
          Cancel
        </Button>
        <Button
          variant="contained"
          onClick={handleSave}
          disabled={saving || !form.userName || !form.email}
          sx={{ bgcolor: CLR.primary, '&:hover': { bgcolor: CLR.primaryDim }, minWidth: 90 }}
        >
          {saving ? <CircularProgress size={18} color="inherit" /> : 'Save'}
        </Button>
      </DialogActions>
    </Dialog>
  );
}

/* ─────────────────────────────────────────
 * Delete Confirm Dialog
 * ───────────────────────────────────────── */
function DeleteConfirmDialog({ user, open, onClose, onConfirm, loading }) {
  return (
    <Dialog open={open} onClose={loading ? undefined : onClose} maxWidth="xs" fullWidth>
      <DialogTitle fontWeight={800}>Delete User</DialogTitle>
      <DialogContent>
        <Typography variant="body2">
          Are you sure you want to delete <strong>{user?.userName}</strong>? This cannot be undone.
        </Typography>
      </DialogContent>
      <DialogActions sx={{ px: 3, pb: 2, gap: 1 }}>
        <Button onClick={onClose} disabled={loading} sx={{ color: CLR.onSurfaceVar }}>
          Cancel
        </Button>
        <Button
          variant="contained"
          color="error"
          onClick={onConfirm}
          disabled={loading}
          sx={{ minWidth: 90 }}
        >
          {loading ? <CircularProgress size={18} color="inherit" /> : 'Delete'}
        </Button>
      </DialogActions>
    </Dialog>
  );
}

/* ─────────────────────────────────────────
 * Sidebar content
 * ───────────────────────────────────────── */
function SidebarContent({ activePath, onNav, onLogout }) {
  return (
    <Box sx={{ display: 'flex', flexDirection: 'column', height: '100%' }}>
      <Box sx={{ px: 3, py: 4 }}>
        <Typography variant="h6" fontWeight={800} sx={{ color: '#1a3a2a', letterSpacing: -0.5 }}>
          Admin Console
        </Typography>
      </Box>

      <List disablePadding sx={{ px: 1.5, flex: 1 }}>
        {NAV_ITEMS.map((item) => {
          const active = activePath === item.path;
          return (
            <ListItemButton
              key={item.path}
              onClick={() => onNav(item.path)}
              sx={{
                borderRadius: 2,
                mb: 0.5,
                borderRight: active ? `4px solid ${CLR.primary}` : '4px solid transparent',
                bgcolor: active ? '#e8f5e9' : 'transparent',
                color: active ? CLR.primary : CLR.onSurfaceVar,
                fontWeight: active ? 700 : 500,
                '&:hover': { bgcolor: '#f0f7f2' },
                transition: 'all 0.15s',
              }}
            >
              <ListItemIcon sx={{ minWidth: 36, color: 'inherit' }}>{item.icon}</ListItemIcon>
              <ListItemText
                primary={item.label}
                slotProps={{ primary: { fontWeight: active ? 700 : 500, fontSize: 14 } }}
              />
            </ListItemButton>
          );
        })}
      </List>

      <Divider sx={{ opacity: 0.3 }} />

      <Box sx={{ p: 2.5, display: 'flex', alignItems: 'center', gap: 1.5 }}>
        <Avatar sx={{ width: 36, height: 36, bgcolor: '#e8f5e9', color: CLR.primary, fontWeight: 700, fontSize: 13 }}>
          AD
        </Avatar>
        <Box sx={{ flex: 1, minWidth: 0 }}>
          <Typography variant="body2" fontWeight={700} noWrap>Admin User</Typography>
          <Typography variant="caption" color="text.secondary">Super Admin</Typography>
        </Box>
        <Tooltip title="Logout">
          <IconButton size="small" onClick={onLogout} sx={{ color: 'error.main' }}>
            <Logout fontSize="small" />
          </IconButton>
        </Tooltip>
      </Box>
    </Box>
  );
}

/* ─────────────────────────────────────────
 * Admin Chat Panel
 * ───────────────────────────────────────── */
function AdminChatPanel({ isMobile }) {
  const [users, setUsers]               = useState([]);
  const [usersLoading, setUsersLoading] = useState(true);
  const [selectedUser, setSelectedUser] = useState(null);
  const [messages, setMessages]         = useState([]);
  const [msgsLoading, setMsgsLoading]   = useState(false);
  const [input, setInput]               = useState('');
  const [sending, setSending]           = useState(false);
  const messagesEndRef = useRef(null);
  const inputRef       = useRef(null);

  useEffect(() => {
    getConversations()
      .then((res) => setUsers(res.data))
      .catch(() => {})
      .finally(() => setUsersLoading(false));
  }, []);

  const fetchMessages = useCallback(async (silent = false) => {
    if (!selectedUser) return;
    if (!silent) setMsgsLoading(true);
    try {
      const { data } = await getConversation(selectedUser.userId);
      setMessages(data);
    } catch {} finally {
      if (!silent) setMsgsLoading(false);
    }
  }, [selectedUser]);

  useEffect(() => {
    if (!selectedUser) return;
    fetchMessages();
    const id = setInterval(() => fetchMessages(true), 5000);
    return () => clearInterval(id);
  }, [fetchMessages, selectedUser]);

  useEffect(() => {
    messagesEndRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [messages]);

  const handleSelectUser = (user) => {
    setSelectedUser(user);
    setMessages([]);
    setInput('');
  };

  const handleSend = async () => {
    const text = input.trim();
    if (!text || sending || !selectedUser) return;
    setSending(true);
    setInput('');
    try {
      const { data } = await sendAdminMessage(selectedUser.userId, text);
      setMessages((prev) => [...prev, data]);
      setUsers((prev) =>
        prev.map((u) =>
          u.userId === selectedUser.userId
            ? { ...u, lastMessage: text, lastMessageAt: data.sentAt }
            : u
        )
      );
    } catch {
      setInput(text);
    } finally {
      setSending(false);
      inputRef.current?.focus();
    }
  };

  const handleKeyDown = (e) => {
    if (e.key === 'Enter' && !e.shiftKey) { e.preventDefault(); handleSend(); }
  };

  const showList   = !isMobile || !selectedUser;
  const showThread = !isMobile || !!selectedUser;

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
          <Box sx={{ px: 2.5, py: 2, borderBottom: `1px solid ${CLR.outlineVar}26`, flexShrink: 0 }}>
            <Typography variant="subtitle2" fontWeight={800} sx={{ color: CLR.onSurface }}>
              Conversations
            </Typography>
          </Box>

          <Box sx={{ overflowY: 'auto', flex: 1 }}>
            {usersLoading ? (
              <Box sx={{ p: 4, display: 'flex', justifyContent: 'center' }}>
                <CircularProgress size={24} sx={{ color: CLR.primary }} />
              </Box>
            ) : users.length === 0 ? (
              <Box sx={{ p: 5, textAlign: 'center' }}>
                <Typography variant="body2" color="text.secondary">No users yet.</Typography>
              </Box>
            ) : (
              users.map((user) => {
                const { bg, text } = avatarColor(user.userId);
                const isActive = user.userId === selectedUser?.userId;
                return (
                  <Box
                    key={user.userId}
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
                    <Avatar sx={{ width: 42, height: 42, bgcolor: bg, color: text, fontWeight: 700, fontSize: 13, flexShrink: 0 }}>
                      {user.userName?.slice(0, 2).toUpperCase()}
                    </Avatar>
                    <Box sx={{ flex: 1, minWidth: 0 }}>
                      <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'baseline', gap: 1 }}>
                        <Typography variant="body2" fontWeight={700} noWrap sx={{ color: CLR.onSurface }}>
                          {user.userName}
                        </Typography>
                        {user.lastMessageAt && (
                          <Typography variant="caption" sx={{ color: CLR.onSurfaceVar, flexShrink: 0, fontSize: 11 }}>
                            {formatTime(user.lastMessageAt)}
                          </Typography>
                        )}
                      </Box>
                      <Typography variant="caption" sx={{ color: CLR.onSurfaceVar }} noWrap>
                        {user.lastMessage ?? <em>No messages yet</em>}
                      </Typography>
                    </Box>
                  </Box>
                );
              })
            )}
          </Box>
        </Box>
      )}

      {/* ── Right: conversation thread ── */}
      {showThread && (
        <Box sx={{ flex: 1, display: 'flex', flexDirection: 'column', overflow: 'hidden' }}>
          {!selectedUser ? (
            <Box sx={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: 1.5, color: 'text.disabled' }}>
              <SupportAgent sx={{ fontSize: 56 }} />
              <Typography variant="body1" fontWeight={600} color="text.secondary">
                Select a conversation
              </Typography>
              <Typography variant="body2" color="text.disabled">
                Choose a user from the list to view their messages.
              </Typography>
            </Box>
          ) : (
            <>
              {/* Thread header */}
              <Box sx={{ px: 2.5, py: 1.5, borderBottom: `1px solid ${CLR.outlineVar}26`, bgcolor: CLR.surfaceLowest, display: 'flex', alignItems: 'center', gap: 1.5, flexShrink: 0 }}>
                {isMobile && (
                  <IconButton size="small" onClick={() => setSelectedUser(null)} sx={{ mr: 0.5 }}>
                    <ArrowBack fontSize="small" />
                  </IconButton>
                )}
                {(() => {
                  const { bg, text } = avatarColor(selectedUser.userId);
                  return (
                    <Avatar sx={{ width: 36, height: 36, bgcolor: bg, color: text, fontWeight: 700, fontSize: 13 }}>
                      {selectedUser.userName?.slice(0, 2).toUpperCase()}
                    </Avatar>
                  );
                })()}
                <Box>
                  <Typography variant="body2" fontWeight={700} sx={{ color: CLR.onSurface }}>
                    {selectedUser.userName}
                  </Typography>
                  <Typography variant="caption" sx={{ color: CLR.onSurfaceVar }}>
                    {selectedUser.email}
                  </Typography>
                </Box>
              </Box>

              {/* Messages */}
              <Box sx={{ flex: 1, overflowY: 'auto', p: 2, display: 'flex', flexDirection: 'column', gap: 1.5 }}>
                {msgsLoading ? (
                  <Box sx={{ flex: 1, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                    <CircularProgress size={28} sx={{ color: CLR.primary }} />
                  </Box>
                ) : messages.length === 0 ? (
                  <Box sx={{ flex: 1, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                    <Typography variant="body2" color="text.secondary">
                      No messages yet. Start the conversation.
                    </Typography>
                  </Box>
                ) : (
                  messages.map((msg) => {
                    const isAdmin = msg.senderIsAdmin;
                    const { bg, text } = avatarColor(selectedUser.userId);
                    return (
                      <Box
                        key={msg.id}
                        sx={{ display: 'flex', justifyContent: isAdmin ? 'flex-end' : 'flex-start', alignItems: 'flex-end', gap: 1 }}
                      >
                        {!isAdmin && (
                          <Avatar sx={{ width: 28, height: 28, bgcolor: bg, color: text, fontWeight: 700, fontSize: 11, flexShrink: 0, mb: 0.25 }}>
                            {selectedUser.userName?.slice(0, 2).toUpperCase()}
                          </Avatar>
                        )}
                        <Box sx={{ maxWidth: '70%' }}>
                          <Box sx={{
                            px: 2, py: 1.25,
                            borderRadius: isAdmin ? '18px 18px 4px 18px' : '18px 18px 18px 4px',
                            bgcolor: isAdmin ? CLR.primary : '#f0f0f0',
                            color: isAdmin ? '#fff' : CLR.onSurface,
                            wordBreak: 'break-word',
                          }}>
                            <Typography variant="body2" sx={{ lineHeight: 1.5 }}>{msg.content}</Typography>
                          </Box>
                          <Typography variant="caption" color="text.disabled" sx={{ display: 'block', mt: 0.4, textAlign: isAdmin ? 'right' : 'left', px: 0.5 }}>
                            {formatTime(msg.sentAt)}
                          </Typography>
                        </Box>
                      </Box>
                    );
                  })
                )}
                <div ref={messagesEndRef} />
              </Box>

              {/* Input */}
              <Box sx={{ px: 2.5, py: 2, borderTop: `1px solid ${CLR.outlineVar}26`, display: 'flex', gap: 1, flexShrink: 0, bgcolor: CLR.surfaceLowest }}>
                <TextField
                  inputRef={inputRef}
                  fullWidth
                  multiline
                  maxRows={4}
                  placeholder="Reply to user…"
                  value={input}
                  onChange={(e) => setInput(e.target.value)}
                  onKeyDown={handleKeyDown}
                  disabled={sending}
                  size="small"
                  sx={{ '& .MuiOutlinedInput-root': { borderRadius: 3 } }}
                />
                <Tooltip title="Send (Enter)">
                  <span>
                    <IconButton
                      onClick={handleSend}
                      disabled={!input.trim() || sending}
                      sx={{
                        bgcolor: CLR.primary,
                        color: 'white',
                        width: 40,
                        height: 40,
                        alignSelf: 'flex-end',
                        '&:hover': { bgcolor: CLR.primaryDim },
                        '&.Mui-disabled': { bgcolor: 'action.disabledBackground', color: 'action.disabled' },
                      }}
                    >
                      {sending
                        ? <CircularProgress size={18} color="inherit" />
                        : <Send fontSize="small" />}
                    </IconButton>
                  </span>
                </Tooltip>
              </Box>
            </>
          )}
        </Box>
      )}
    </Box>
  );
}

/* ─────────────────────────────────────────
 * Page
 * ───────────────────────────────────────── */
export default function AdminDashboardPage() {
  const navigate = useNavigate();
  const { logout } = useAuth();
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('md'));
  const [drawerOpen, setDrawerOpen] = useState(false);
  const [view, setView] = useState('overview'); // 'overview' | 'chat'

  const [userCount, setUserCount] = useState(null);
  const [countLoading, setCountLoading] = useState(true);
  const [countError, setCountError] = useState(false);

  const [goalData, setGoalData] = useState([]);
  const [goalLoading, setGoalLoading] = useState(true);

  const [genderData, setGenderData] = useState([]);
  const [genderLoading, setGenderLoading] = useState(true);

  const [users, setUsers] = useState([]);
  const [usersLoading, setUsersLoading] = useState(true);
  const [editTarget, setEditTarget] = useState(null);
  const [deleteTarget, setDeleteTarget] = useState(null);
  const [deleteLoading, setDeleteLoading] = useState(false);

  const fetchUsers = () =>
    getUsers().then((res) => setUsers(res.data.users)).catch(() => {});

  useEffect(() => {
    getUserCount()
      .then((res) => setUserCount(res.data.count))
      .catch(() => setCountError(true))
      .finally(() => setCountLoading(false));

    getGoalDistribution()
      .then((res) =>
        setGoalData(
          res.data.map((d) => ({
            name:
              d.goal === 'WeightLoss'
                ? 'Weight Loss'
                : d.goal === 'WeightGain'
                ? 'Weight Gain'
                : 'Maintenance',
            value: d.count,
          }))
        )
      )
      .finally(() => setGoalLoading(false));

    getGenderDistribution()
      .then((res) => setGenderData(res.data.map((d) => ({ name: d.gender, value: d.count }))))
      .finally(() => setGenderLoading(false));

    getUsers()
      .then((res) => setUsers(res.data.users))
      .catch(() => {})
      .finally(() => setUsersLoading(false));
  }, []);

  const handleLogout = () => {
    logout();
    navigate('/login', { replace: true });
  };

  const handleNav = (path) => {
    setDrawerOpen(false);
    if (path === '/admin') setView('overview');
    else if (path === '/admin/chat') setView('chat');
  };

  const handleDeleteConfirm = async () => {
    if (!deleteTarget) return;
    setDeleteLoading(true);
    try {
      await deleteUser(deleteTarget.id);
      setUsers((prev) => prev.filter((u) => u.id !== deleteTarget.id));
      setUserCount((c) => (c !== null ? c - 1 : c));
      setDeleteTarget(null);
    } catch {
      // keep dialog open so user can retry
    } finally {
      setDeleteLoading(false);
    }
  };

  const handleEditSaved = () => {
    setEditTarget(null);
    fetchUsers();
  };

  return (
    <Box sx={{ display: 'flex', minHeight: '100vh', height: view === 'chat' ? '100vh' : undefined, bgcolor: CLR.surface }}>

      {/* ── Permanent sidebar (desktop) ── */}
      {!isMobile && (
        <Box
          component="aside"
          sx={{
            width: SIDEBAR_W,
            flexShrink: 0,
            position: 'sticky',
            top: 0,
            height: '100vh',
            bgcolor: CLR.surfaceLowest,
            borderRight: `1px solid ${CLR.outlineVar}26`,
            overflowY: 'auto',
          }}
        >
          <SidebarContent activePath={view === 'chat' ? '/admin/chat' : '/admin'} onNav={handleNav} onLogout={handleLogout} />
        </Box>
      )}

      {/* ── Temporary drawer (mobile) ── */}
      {isMobile && (
        <Drawer
          anchor="left"
          open={drawerOpen}
          onClose={() => setDrawerOpen(false)}
          slotProps={{ paper: { sx: { width: SIDEBAR_W, bgcolor: CLR.surfaceLowest } } }}
        >
          <SidebarContent activePath={view === 'chat' ? '/admin/chat' : '/admin'} onNav={handleNav} onLogout={handleLogout} />
        </Drawer>
      )}

      {/* ── Main content ── */}
      <Box component="main" sx={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', overflow: view === 'chat' ? 'hidden' : undefined }}>

        {/* Top bar */}
        <Box
          component="header"
          sx={{
            position: 'sticky',
            top: 0,
            zIndex: 100,
            px: 3,
            py: 2,
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            bgcolor: 'rgba(249,249,249,0.75)',
            backdropFilter: 'blur(20px)',
            WebkitBackdropFilter: 'blur(20px)',
            borderBottom: `1px solid ${CLR.outlineVar}26`,
          }}
        >
          <Box sx={{ display: 'flex', alignItems: 'center', gap: 1.5 }}>
            {isMobile && (
              <IconButton size="small" onClick={() => setDrawerOpen(true)}>
                <MenuIcon />
              </IconButton>
            )}
            <Typography variant="h5" fontWeight={900} sx={{ color: '#1a3a2a', letterSpacing: -0.5 }}>
              Vitality Dashboard
            </Typography>
          </Box>
        </Box>

        {/* Page body */}
        {view === 'chat' && <AdminChatPanel isMobile={isMobile} />}
        <Box sx={{ p: { xs: 2, md: 4 }, display: view === 'overview' ? 'flex' : 'none', flexDirection: 'column', gap: 4 }}>

          {/* ── Stats row ── */}
          <Box sx={{ display: 'flex', gap: 3, flexWrap: 'wrap' }}>
            <Paper
              elevation={0}
              sx={{
                flex: '1 1 220px',
                maxWidth: 300,
                borderRadius: 3,
                p: 3,
                bgcolor: CLR.surfaceLowest,
                boxShadow: '0 4px 24px rgba(18,109,58,0.07)',
                display: 'flex',
                alignItems: 'center',
                gap: 2,
                border: `1px solid ${CLR.primaryContainer}`,
                position: 'relative',
                overflow: 'hidden',
                transition: 'box-shadow 0.2s',
                '&:hover': { boxShadow: '0 8px 32px rgba(18,109,58,0.13)' },
              }}
            >
              <Box
                sx={{
                  position: 'absolute', right: -18, top: -18,
                  width: 90, height: 90, borderRadius: '50%',
                  bgcolor: CLR.primaryContainer, opacity: 0.35,
                }}
              />
              <Box
                sx={{
                  width: 48, height: 48, borderRadius: 2, bgcolor: '#e8f5e9',
                  display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0,
                }}
              >
                <PeopleAlt sx={{ color: CLR.primary, fontSize: 26 }} />
              </Box>
              <Box>
                <Typography variant="caption" sx={{ color: CLR.onSurfaceVar, fontWeight: 600, textTransform: 'uppercase', letterSpacing: 0.8 }}>
                  Registered Users
                </Typography>
                <Typography
                  variant="h4"
                  fontWeight={900}
                  sx={{ color: countError ? 'error.main' : CLR.onSurface, letterSpacing: -1, lineHeight: 1.1, mt: 0.25 }}
                >
                  {countLoading ? '—' : countError ? 'Error' : userCount.toLocaleString()}
                </Typography>
              </Box>
            </Paper>
          </Box>

          {/* ── Distribution Charts ── */}
          <Box sx={{ display: 'flex', gap: 3, flexWrap: 'wrap' }}>

            <Paper
              elevation={0}
              sx={{
                flex: '1 1 320px', borderRadius: 3, p: 3,
                bgcolor: CLR.surfaceLowest,
                boxShadow: '0 4px 24px rgba(18,109,58,0.07)',
                border: `1px solid ${CLR.primaryContainer}`,
              }}
            >
              <Typography variant="subtitle2" fontWeight={800} sx={{ color: CLR.onSurface, mb: 0.5, letterSpacing: -0.2 }}>
                Goal Distribution
              </Typography>
              <Typography variant="caption" sx={{ color: CLR.onSurfaceVar }}>
                Users by fitness goal (profile complete)
              </Typography>
              {goalLoading ? (
                <Box sx={{ height: 220, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <Typography variant="body2" color="text.secondary">Loading…</Typography>
                </Box>
              ) : goalData.every((d) => d.value === 0) ? (
                <Box sx={{ height: 220, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <Typography variant="body2" color="text.secondary">No profile data yet</Typography>
                </Box>
              ) : (
                <ResponsiveContainer width="100%" height={220}>
                  <PieChart>
                    <Pie
                      data={goalData} cx="50%" cy="50%" innerRadius={55} outerRadius={85} paddingAngle={3} dataKey="value"
                      label={({ value, percent }) => `${value} (${Math.round(percent * 100)}%)`}
                      labelLine={{ stroke: CLR.outlineVar }}
                    >
                      {goalData.map((entry, index) => (
                        <Cell key={entry.name} fill={['#126d3a', '#60b97a', '#a0f5b4'][index % 3]} />
                      ))}
                    </Pie>
                    <ChartTooltip
                      formatter={(value, name) => [`${value} users`, name]}
                      contentStyle={{ borderRadius: 10, border: `1px solid ${CLR.primaryContainer}`, fontSize: 13 }}
                    />
                    <Legend iconType="circle" iconSize={10} wrapperStyle={{ fontSize: 13, paddingTop: 8 }} />
                  </PieChart>
                </ResponsiveContainer>
              )}
            </Paper>

            <Paper
              elevation={0}
              sx={{
                flex: '1 1 320px', borderRadius: 3, p: 3,
                bgcolor: CLR.surfaceLowest,
                boxShadow: '0 4px 24px rgba(18,109,58,0.07)',
                border: `1px solid ${CLR.primaryContainer}`,
              }}
            >
              <Typography variant="subtitle2" fontWeight={800} sx={{ color: CLR.onSurface, mb: 0.5, letterSpacing: -0.2 }}>
                Gender Distribution
              </Typography>
              <Typography variant="caption" sx={{ color: CLR.onSurfaceVar }}>
                Users by gender (profile complete)
              </Typography>
              {genderLoading ? (
                <Box sx={{ height: 220, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <Typography variant="body2" color="text.secondary">Loading…</Typography>
                </Box>
              ) : genderData.every((d) => d.value === 0) ? (
                <Box sx={{ height: 220, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <Typography variant="body2" color="text.secondary">No profile data yet</Typography>
                </Box>
              ) : (
                <ResponsiveContainer width="100%" height={220}>
                  <PieChart>
                    <Pie
                      data={genderData} cx="50%" cy="50%" innerRadius={55} outerRadius={85} paddingAngle={3} dataKey="value"
                      label={({ value, percent }) => `${value} (${Math.round(percent * 100)}%)`}
                      labelLine={{ stroke: CLR.outlineVar }}
                    >
                      {genderData.map((entry, index) => (
                        <Cell key={entry.name} fill={['#3b82f6', '#ec4899'][index % 2]} />
                      ))}
                    </Pie>
                    <ChartTooltip
                      formatter={(value, name) => [`${value} users`, name]}
                      contentStyle={{ borderRadius: 10, border: `1px solid ${CLR.primaryContainer}`, fontSize: 13 }}
                    />
                    <Legend iconType="circle" iconSize={10} wrapperStyle={{ fontSize: 13, paddingTop: 8 }} />
                  </PieChart>
                </ResponsiveContainer>
              )}
            </Paper>

          </Box>

          {/* ── Manage Users ── */}
          <Box sx={{ maxWidth: 640 }}>
            <Box sx={{ mb: 2 }}>
              <Typography variant="h6" fontWeight={800} sx={{ color: CLR.onSurface, letterSpacing: -0.3 }}>
                Manage Users
              </Typography>
            </Box>

            <Paper
              elevation={0}
              sx={{
                bgcolor: CLR.surfaceLowest,
                borderRadius: 3,
                overflow: 'hidden',
                boxShadow: '0 4px 24px rgba(0,0,0,0.02)',
                border: `1px solid ${CLR.outlineVar}26`,
              }}
            >
              {usersLoading ? (
                <Box sx={{ py: 4, display: 'flex', justifyContent: 'center' }}>
                  <CircularProgress size={28} sx={{ color: CLR.primary }} />
                </Box>
              ) : users.length === 0 ? (
                <Box sx={{ py: 4, textAlign: 'center' }}>
                  <Typography variant="body2" color="text.secondary">No users found.</Typography>
                </Box>
              ) : (
                users.map((user, i, arr) => {
                  const { bg, text } = avatarColor(user.id);
                  return (
                    <Box key={user.id}>
                      <Box
                        sx={{
                          display: 'flex',
                          alignItems: 'center',
                          justifyContent: 'space-between',
                          px: 2.5,
                          py: 2,
                          transition: 'background 0.15s',
                          '&:hover': { bgcolor: CLR.surfaceLow },
                        }}
                      >
                        <Box sx={{ display: 'flex', alignItems: 'center', gap: 2, minWidth: 0 }}>
                          <Avatar sx={{ width: 46, height: 46, bgcolor: bg, color: text, fontWeight: 700, fontSize: 14, flexShrink: 0 }}>
                            {user.userName?.slice(0, 2).toUpperCase()}
                          </Avatar>
                          <Box sx={{ minWidth: 0 }}>
                            <Typography variant="body2" fontWeight={700} sx={{ color: CLR.onSurface }} noWrap>
                              {user.userName}
                            </Typography>
                            <Typography variant="caption" sx={{ color: CLR.onSurfaceVar }} noWrap>
                              {user.email}
                              {user.roles?.length > 0 && ` · ${user.roles.join(', ')}`}
                            </Typography>
                          </Box>
                        </Box>
                        <Box sx={{ display: 'flex', gap: 0.5, flexShrink: 0 }}>
                          <Tooltip title="Edit user">
                            <IconButton
                              size="small"
                              onClick={() => setEditTarget(user)}
                              sx={{ color: CLR.outlineVar, '&:hover': { color: CLR.primary } }}
                            >
                              <Edit fontSize="small" />
                            </IconButton>
                          </Tooltip>
                          <Tooltip title="Delete user">
                            <IconButton
                              size="small"
                              onClick={() => setDeleteTarget(user)}
                              sx={{ color: CLR.outlineVar, '&:hover': { color: 'error.main' } }}
                            >
                              <DeleteRounded fontSize="small" />
                            </IconButton>
                          </Tooltip>
                        </Box>
                      </Box>
                      {i < arr.length - 1 && <Divider sx={{ opacity: 0.5, mx: 2.5 }} />}
                    </Box>
                  );
                })
              )}
            </Paper>
          </Box>

        </Box>
      </Box>

      <EditUserDialog
        user={editTarget}
        open={!!editTarget}
        onClose={() => setEditTarget(null)}
        onSaved={handleEditSaved}
      />
      <DeleteConfirmDialog
        user={deleteTarget}
        open={!!deleteTarget}
        onClose={() => !deleteLoading && setDeleteTarget(null)}
        onConfirm={handleDeleteConfirm}
        loading={deleteLoading}
      />
    </Box>
  );
}
