import { useState } from 'react';
import { useNavigate, useLocation } from 'react-router-dom';
import {
  AppBar,
  Avatar,
  Box,
  Drawer,
  IconButton,
  List,
  ListItemButton,
  ListItemIcon,
  ListItemText,
  Menu,
  MenuItem,
  Tab,
  Tabs,
  Toolbar,
  Typography,
  useMediaQuery,
  useTheme,
} from '@mui/material';
import {
  HomeRounded,
  Logout,
  Menu as MenuIcon,
  MenuBook,
  Notifications,
  Person,
  RestaurantMenu,
  SupportAgent,
  Timeline,
} from '@mui/icons-material';
import { useAuth } from '../contexts/AuthContext';

const NAV_TABS = [
  { label: 'Home', path: '/', icon: <HomeRounded fontSize="small" /> },
  { label: 'Food Tracking', path: '/food-tracking', icon: <RestaurantMenu fontSize="small" /> },
  { label: 'My Plan', path: '/my-plan', icon: <MenuBook fontSize="small" /> },
  { label: 'Progress', path: '/progress', icon: <Timeline fontSize="small" /> },
  { label: 'Notifications', path: '/notifications', icon: <Notifications fontSize="small" /> },
  { label: 'Support', path: '/chat', icon: <SupportAgent fontSize="small" /> },
  { label: 'Profile', path: '/profile', icon: <Person fontSize="small" /> },
];

export default function AppNavbar() {
  const navigate = useNavigate();
  const location = useLocation();
  const { logout } = useAuth();
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('md'));

  const [profileAnchor, setProfileAnchor] = useState(null);
  const [drawerOpen, setDrawerOpen] = useState(false);

  const handleLogout = () => {
    setProfileAnchor(null);
    setDrawerOpen(false);
    logout();
    navigate('/login', { replace: true });
  };

  const closeDrawer = () => setDrawerOpen(false);

  return (
    <>
      <AppBar
        position="sticky"
        elevation={0}
        sx={{ borderBottom: '1px solid', borderColor: 'divider', bgcolor: 'background.paper' }}
      >
        <Toolbar sx={{ gap: 1 }}>
          {/* Logo */}
          <Typography
            variant="h6"
            fontWeight={700}
            color="primary"
            sx={{ flexShrink: 0, letterSpacing: -0.5, cursor: 'pointer' }}
            onClick={() => navigate('/')}
          >
            NutriPulse
          </Typography>

          {/* Desktop nav tabs */}
          {!isMobile && (
            <Tabs
              value={location.pathname}
              onChange={(_, path) => navigate(path)}
              sx={{ flexGrow: 1, ml: 1 }}
              textColor="primary"
              indicatorColor="primary"
            >
              {NAV_TABS.map((tab) => (
                <Tab key={tab.path} value={tab.path} label={tab.label} sx={{ fontWeight: 600, textTransform: 'none' }} />
              ))}
            </Tabs>
          )}

          <Box sx={{ flexGrow: 1 }} />

          {/* Desktop: profile avatar + dropdown */}
          {!isMobile && (
            <>
              <IconButton onClick={(e) => setProfileAnchor(e.currentTarget)} size="small">
                <Avatar sx={{ width: 34, height: 34, bgcolor: 'primary.main', fontSize: 16 }}>
                  <Person fontSize="small" />
                </Avatar>
              </IconButton>

              <Menu
                anchorEl={profileAnchor}
                open={Boolean(profileAnchor)}
                onClose={() => setProfileAnchor(null)}
                transformOrigin={{ horizontal: 'right', vertical: 'top' }}
                anchorOrigin={{ horizontal: 'right', vertical: 'bottom' }}
              >
                <MenuItem
                  onClick={() => { setProfileAnchor(null); navigate('/profile'); }}
                  sx={{ gap: 1 }}
                >
                  <Person fontSize="small" />
                  Profile
                </MenuItem>
                <MenuItem onClick={handleLogout} sx={{ gap: 1, color: 'error.main' }}>
                  <Logout fontSize="small" />
                  Logout
                </MenuItem>
              </Menu>
            </>
          )}

          {/* Mobile: hamburger button */}
          {isMobile && (
            <IconButton
              onClick={() => setDrawerOpen(true)}
              size="small"
              edge="end"
              aria-label="open menu"
            >
              <MenuIcon />
            </IconButton>
          )}
        </Toolbar>
      </AppBar>

      {/* Mobile drawer */}
      <Drawer
        anchor="right"
        open={drawerOpen}
        onClose={closeDrawer}
        slotProps={{ paper: { sx: { width: 240 } } }}
      >
        <Box sx={{ pt: 2 }}>
          <Typography
            variant="h6"
            fontWeight={700}
            color="primary"
            sx={{ px: 2, mb: 1, letterSpacing: -0.5 }}
          >
            NutriPulse
          </Typography>

          <List disablePadding>
            {NAV_TABS.map((tab) => (
              <ListItemButton
                key={tab.path}
                selected={location.pathname === tab.path}
                onClick={() => { navigate(tab.path); closeDrawer(); }}
                sx={{ mx: 1, borderRadius: 2, mb: 0.5 }}
              >
                <ListItemIcon sx={{ minWidth: 36 }}>{tab.icon}</ListItemIcon>
                <ListItemText
                  primary={tab.label}
                  slotProps={{ primary: { fontWeight: 600, fontSize: 14 } }}
                />
              </ListItemButton>
            ))}

            <ListItemButton
              onClick={handleLogout}
              sx={{ mx: 1, borderRadius: 2, color: 'error.main' }}
            >
              <ListItemIcon sx={{ minWidth: 36 }}>
                <Logout fontSize="small" color="error" />
              </ListItemIcon>
              <ListItemText
                primary="Logout"
                slotProps={{ primary: { fontWeight: 600, fontSize: 14 } }}
              />
            </ListItemButton>
          </List>
        </Box>
      </Drawer>
    </>
  );
}
