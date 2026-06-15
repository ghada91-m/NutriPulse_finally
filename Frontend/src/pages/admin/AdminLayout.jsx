import { useState } from 'react';
import { Outlet, useLocation, useNavigate } from 'react-router-dom';
import {
  Avatar,
  Box,
  Divider,
  Drawer,
  IconButton,
  List,
  ListItemButton,
  ListItemIcon,
  ListItemText,
  Tooltip,
  Typography,
  useMediaQuery,
  useTheme,
} from '@mui/material';
import {
  DashboardRounded,
  Logout,
  Menu as MenuIcon,
  Restaurant,
  SupportAgent,
} from '@mui/icons-material';
import { useAuth } from '../../contexts/AuthContext';
import { CLR, SIDEBAR_W } from './utils';

const NAV_ITEMS = [
  { label: 'Overview',        icon: <DashboardRounded fontSize="small" />, path: '/admin' },
  { label: 'Meal Management', icon: <Restaurant fontSize="small" />,       path: '/admin/meals' },
  { label: 'Support Chat',    icon: <SupportAgent fontSize="small" />,     path: '/admin/chat' },
];

const PAGE_TITLES = {
  '/admin':       'Vitality Dashboard',
  '/admin/meals': 'Meal Management',
  '/admin/chat':  'Support Chat',
};

const FULL_HEIGHT_PATHS = ['/admin/chat', '/admin/meals'];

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
 * Layout
 * ───────────────────────────────────────── */
export default function AdminLayout() {
  const navigate    = useNavigate();
  const location    = useLocation();
  const { logout }  = useAuth();
  const theme       = useTheme();
  const isMobile    = useMediaQuery(theme.breakpoints.down('md'));
  const [drawerOpen, setDrawerOpen] = useState(false);

  const isFullHeight = FULL_HEIGHT_PATHS.includes(location.pathname);
  const title        = PAGE_TITLES[location.pathname] ?? 'Vitality Dashboard';

  const handleLogout = () => { logout(); navigate('/login', { replace: true }); };
  const handleNav    = (path) => { setDrawerOpen(false); navigate(path); };

  return (
    <Box sx={{
      display: 'flex',
      minHeight: '100vh',
      height: isFullHeight ? '100vh' : undefined,
      bgcolor: CLR.surface,
    }}>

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
          <SidebarContent activePath={location.pathname} onNav={handleNav} onLogout={handleLogout} />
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
          <SidebarContent activePath={location.pathname} onNav={handleNav} onLogout={handleLogout} />
        </Drawer>
      )}

      {/* ── Main ── */}
      <Box
        component="main"
        sx={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', overflow: isFullHeight ? 'hidden' : undefined }}
      >
        {/* Top bar */}
        <Box
          component="header"
          sx={{
            flexShrink: 0,
            position: 'sticky',
            top: 0,
            zIndex: 100,
            px: 3,
            py: 2,
            display: 'flex',
            alignItems: 'center',
            bgcolor: 'rgba(249,249,249,0.75)',
            backdropFilter: 'blur(20px)',
            WebkitBackdropFilter: 'blur(20px)',
            borderBottom: `1px solid ${CLR.outlineVar}26`,
          }}
        >
          {isMobile && (
            <IconButton size="small" onClick={() => setDrawerOpen(true)} sx={{ mr: 1.5 }}>
              <MenuIcon />
            </IconButton>
          )}
          <Typography variant="h5" fontWeight={900} sx={{ color: '#1a3a2a', letterSpacing: -0.5 }}>
            {title}
          </Typography>
        </Box>

        {/* Page content via nested route */}
        <Box sx={{ flex: 1, display: 'flex', flexDirection: 'column', overflow: isFullHeight ? 'hidden' : 'auto' }}>
          <Outlet />
        </Box>
      </Box>
    </Box>
  );
}
