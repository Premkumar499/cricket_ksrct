import { Toaster } from "@/components/ui/toaster";
import { Toaster as Sonner, toast } from "sonner";
import { TooltipProvider } from "@/components/ui/tooltip";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { BrowserRouter, Routes, Route, useLocation } from "react-router-dom";
import { useEffect, lazy, Suspense } from "react";
import Index from "./pages/Index";
import { AuthProvider } from "./context/AuthContext";
import { DataProvider } from "./context/DataContext";

const MatchDetails = lazy(() => import("./pages/MatchDetails"));
const AnnaUniversity = lazy(() => import("./pages/AnnaUniversity"));
const KsrctPage = lazy(() => import("./pages/KsrctPage"));
const Schedule = lazy(() => import("./pages/Schedule"));
const Venue = lazy(() => import("./pages/Venue"));
const Teams = lazy(() => import("./pages/Teams"));
const Results = lazy(() => import("./pages/Results"));
const Discover = lazy(() => import("./pages/Discover"));
const Accommodation = lazy(() => import("./pages/Accommodation"));
const Food = lazy(() => import("./pages/Food"));
const Transport = lazy(() => import("./pages/Transport"));
const Contacts = lazy(() => import("./pages/Contacts"));
const Emergency = lazy(() => import("./pages/Emergency"));
const Rules = lazy(() => import("./pages/Rules"));
const Gallery = lazy(() => import("./pages/Gallery"));
const Feedback = lazy(() => import("./pages/Feedback"));
const Notifications = lazy(() => import("./pages/Notifications"));
const PrivacyPolicy = lazy(() => import("./pages/PrivacyPolicy"));
const Committee = lazy(() => import("./pages/Committee"));
const More = lazy(() => import("./pages/More"));
const NotFound = lazy(() => import("./pages/NotFound"));

const AdminLogin = lazy(() => import("@/pages/admin/Login"));
const AdminLayout = lazy(() => import("@/layouts/AdminLayout"));
const AdminDashboard = lazy(() => import("@/pages/admin/Dashboard"));
const AdminMatches = lazy(() => import("@/pages/admin/ManageMatches"));
const AdminTeams = lazy(() => import("@/pages/admin/ManageTeams"));
const AdminVenues = lazy(() => import("@/pages/admin/ManageVenues"));
const AdminAnnouncements = lazy(() => import("@/pages/admin/ManageAnnouncements"));
const AdminGallery = lazy(() => import("@/pages/admin/ManageGallery"));
const AdminQuickLinks = lazy(() => import("@/pages/admin/ManageQuickLinks"));
const AdminFeedback = lazy(() => import("@/pages/admin/ManageFeedback"));

const PageLoader = () => (
  <div className="min-h-[60vh] flex items-center justify-center">
    <div className="h-8 w-8 animate-spin rounded-full border-4 border-primary border-t-transparent" />
  </div>
);

const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      staleTime: 30_000,
      gcTime: 5 * 60_000,
      refetchOnWindowFocus: false,
      retry: (failureCount, error: any) => {
        if (error?.status && error.status >= 400 && error.status < 500) {
          return false;
        }
        return failureCount < 2;
      },
    },
  },
});

const ScrollToTop = () => {
  const { pathname } = useLocation();

  useEffect(() => {
    window.scrollTo(0, 0);
  }, [pathname]);

  return null;
};

const App = () => {
  useEffect(() => {
    const timer = setTimeout(() => {
      toast("Stay Updated!", {
        description: "Join our official WhatsApp group for live updates and announcements.",
        action: {
          label: "Join Now",
          onClick: () =>
            window.open(
              "https://chat.whatsapp.com/HEJ7diAJAc12i0IzdfeCm7?s=cl&p=a&iam=2",
              "_blank",
              "noopener,noreferrer"
            ),
        },
        duration: 10000,
      });
    }, 2000);

    return () => clearTimeout(timer);
  }, []);

  return (
    <QueryClientProvider client={queryClient}>
      <TooltipProvider>
        <AuthProvider>
          <DataProvider>
            <Toaster />
            <Sonner />
            <BrowserRouter>
              <ScrollToTop />
              <Suspense fallback={<PageLoader />}>
                <Routes>
                  <Route path="/" element={<Index />} />
                  <Route path="/schedule" element={<Schedule />} />
                  <Route path="/venue" element={<Venue />} />
                  <Route path="/teams" element={<Teams />} />
                  <Route path="/results" element={<Results />} />
                  <Route path="/discover" element={<Discover />} />
                  <Route path="/accommodation" element={<Accommodation />} />
                  <Route path="/food" element={<Food />} />
                  <Route path="/transport" element={<Transport />} />
                  <Route path="/contacts" element={<Contacts />} />
                  <Route path="/emergency" element={<Emergency />} />
                  <Route path="/rules" element={<Rules />} />
                  <Route path="/gallery" element={<Gallery />} />
                  <Route path="/feedback" element={<Feedback />} />
                  <Route path="/notifications" element={<Notifications />} />
                  <Route path="/committee" element={<Committee />} />
                  <Route path="/about" element={<Committee />} />
                  <Route path="/privacy-policy" element={<PrivacyPolicy />} />
                  <Route path="/terms" element={<PrivacyPolicy />} />
                  <Route path="/more" element={<More />} />
                  <Route path="/anna-university" element={<AnnaUniversity />} />
                  <Route path="/ksrct" element={<KsrctPage />} />
                  <Route path="/match/:id" element={<MatchDetails />} />

                  {/* Admin Routes */}
                  <Route path="/admin/login" element={<AdminLogin />} />
                  <Route path="/admin" element={<AdminLayout />}>
                    <Route path="dashboard" element={<AdminDashboard />} />
                    <Route path="matches" element={<AdminMatches />} />
                    <Route path="teams" element={<AdminTeams />} />
                    <Route path="venues" element={<AdminVenues />} />
                    <Route path="announcements" element={<AdminAnnouncements />} />
                    <Route path="gallery" element={<AdminGallery />} />
                    <Route path="quick-links" element={<AdminQuickLinks />} />
                    <Route path="feedback" element={<AdminFeedback />} />
                  </Route>

                  <Route path="*" element={<NotFound />} />
                </Routes>
              </Suspense>
            </BrowserRouter>
          </DataProvider>
        </AuthProvider>
      </TooltipProvider>
    </QueryClientProvider>
  );
};

export default App;
