import { BrowserRouter, Navigate, Route, Routes } from 'react-router-dom';
import { CssBaseline, ThemeProvider } from '@mui/material';
import theme from './theme/theme';
import { AuthProvider } from './contexts/AuthContext';
import ProtectedRoute from './components/ProtectedRoute';
import AdminRoute from './components/AdminRoute';
import LoginPage from './pages/LoginPage';
import RegisterPage from './pages/RegisterPage';
import ForgotPasswordPage from './pages/ForgotPasswordPage';
import ResetPasswordPage from './pages/ResetPasswordPage';
import HomePage from './pages/HomePage';
import ProfilePage from './pages/ProfilePage';
import FoodTrackingPage from './pages/FoodTrackingPage';
import NotificationsPage from './pages/NotificationsPage';
import ProgressPage from './pages/ProgressPage';
import MyPlanPage from './pages/MyPlanPage';
import BrowsePlansPage from './pages/BrowsePlansPage';
import PlanDetailPage from './pages/PlanDetailPage';
import AdminLayout from './pages/admin/AdminLayout';
import AdminOverviewPage from './pages/admin/AdminOverviewPage';
import AdminChatPage from './pages/admin/AdminChatPage';
import AdminMealPage from './pages/admin/AdminMealPage';
import ChatPage from './pages/ChatPage';

export default function App() {
  return (
    <ThemeProvider theme={theme}>
      <CssBaseline />
      <AuthProvider>
        <BrowserRouter>
          <Routes>
            {/* Public routes */}
            <Route path="/login" element={<LoginPage />} />
            <Route path="/register" element={<RegisterPage />} />
            <Route path="/forgot-password" element={<ForgotPasswordPage />} />
            <Route path="/reset-password" element={<ResetPasswordPage />} />

            {/* User-only protected routes */}
            <Route element={<ProtectedRoute />}>
              <Route path="/" element={<HomePage />} />
              <Route path="/profile" element={<ProfilePage />} />
              <Route path="/food-tracking" element={<FoodTrackingPage />} />
              <Route path="/notifications" element={<NotificationsPage />} />
              <Route path="/progress" element={<ProgressPage />} />
              <Route path="/my-plan" element={<MyPlanPage />} />
              <Route path="/plans" element={<BrowsePlansPage />} />
              <Route path="/plans/:id" element={<PlanDetailPage />} />
              <Route path="/chat" element={<ChatPage />} />
            </Route>

            {/* Admin-only protected routes */}
            <Route element={<AdminRoute />}>
              <Route path="/admin" element={<AdminLayout />}>
                <Route index element={<AdminOverviewPage />} />
                <Route path="meals" element={<AdminMealPage />} />
                <Route path="chat" element={<AdminChatPage />} />
              </Route>
            </Route>

            {/* Fallback */}
            <Route path="*" element={<Navigate to="/login" replace />} />
          </Routes>
        </BrowserRouter>
      </AuthProvider>
    </ThemeProvider>
  );
}
