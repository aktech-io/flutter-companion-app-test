import { Toaster } from "@/components/ui/toaster";
import { Toaster as Sonner } from "@/components/ui/sonner";
import { TooltipProvider } from "@/components/ui/tooltip";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { BrowserRouter, Routes, Route, Navigate } from "react-router-dom";
import MobileFrame from "@/components/MobileFrame";
import Splash from "@/pages/Splash";
import Onboarding from "@/pages/Onboarding";
import Login from "@/pages/Login";
import Register from "@/pages/Register";
import HomeDashboard from "@/pages/HomeDashboard";
import CourtCalendar from "@/pages/CourtCalendar";
import BookingConfirm from "@/pages/BookingConfirm";
import PaymentProcessing from "@/pages/PaymentProcessing";
import BookingSuccess from "@/pages/BookingSuccess";
import MyBookings from "@/pages/MyBookings";
import BookingDetail from "@/pages/BookingDetail";
import AccountProfile from "@/pages/AccountProfile";
import NotificationSettings from "@/pages/NotificationSettings";
import NotificationInbox from "@/pages/NotificationInbox";
import HelpFAQ from "@/pages/HelpFAQ";
import PaymentHistory from "@/pages/PaymentHistory";
import NotFound from "@/pages/NotFound";

const queryClient = new QueryClient();

const App = () => (
  <QueryClientProvider client={queryClient}>
    <TooltipProvider>
      <Toaster />
      <Sonner />
      <BrowserRouter>
        <MobileFrame>
          <Routes>
            <Route path="/" element={<Navigate to="/splash" replace />} />
            <Route path="/splash" element={<Splash />} />
            <Route path="/onboarding/:step" element={<Onboarding />} />
            <Route path="/login" element={<Login />} />
            <Route path="/register/:step" element={<Register />} />
            <Route path="/home" element={<HomeDashboard />} />
            <Route path="/calendar" element={<CourtCalendar />} />
            <Route path="/booking/confirm" element={<BookingConfirm />} />
            <Route path="/booking/processing" element={<PaymentProcessing />} />
            <Route path="/booking/success" element={<BookingSuccess />} />
            <Route path="/bookings" element={<MyBookings />} />
            <Route path="/bookings/:id" element={<BookingDetail />} />
            <Route path="/account" element={<AccountProfile />} />
            <Route path="/account/notifications" element={<NotificationSettings />} />
            <Route path="/account/transactions" element={<PaymentHistory />} />
            <Route path="/notifications" element={<NotificationInbox />} />
            <Route path="/help" element={<HelpFAQ />} />
            <Route path="*" element={<NotFound />} />
          </Routes>
        </MobileFrame>
      </BrowserRouter>
    </TooltipProvider>
  </QueryClientProvider>
);

export default App;
