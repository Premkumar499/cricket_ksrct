import { Toaster } from "@/components/ui/toaster";
import { Toaster as Sonner, toast } from "sonner";
import { TooltipProvider } from "@/components/ui/tooltip";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { BrowserRouter, Routes, Route, useLocation } from "react-router-dom";
import { useEffect, lazy, Suspense, ComponentType } from "react";
import Index from "./pages/Index";
import { AuthProvider } from "./context/AuthContext";
import { DataProvider } from "./context/DataContext";
import ErrorBoundary from "./components/ErrorBoundary";

const lazyWithRetry = <T extends ComponentType<any>>(
  importer: () => Promise<{ default: T }>
) =>
  lazy(async () => {
    const storageKey = `retry-lazy-${window.location.pathname}`;
    const hasRetried = sessionStorage.getItem(storageKey);

    try {
      const component = await importer();
      sessionStorage.removeItem(storageKey);
      return component;
    } catch (error) {
      if (!hasRetried) {
        sessionStorage.setItem(storageKey, "true");
        window.location.reload();
        return new Promise<{ default: T }>(() => {});
      }
      throw error;
    }
  });

const AnnaUniversity = lazyWithRetry(() => import("./pages/AnnaUniversity"));
const KsrctPage = lazyWithRetry(() => import("./pages/KsrctPage"));
const Schedule = lazyWithRetry(() => import("./pages/Schedule"));
const Venue = lazyWithRetry(() => import("./pages/Venue"));
const Teams = lazyWithRetry(() => import("./pages/Teams"));
const Results = lazyWithRetry(() => import("./pages/Results"));
const Discover = lazyWithRetry(() => import("./pages/Discover"));
const Accommodation = lazyWithRetry(() => import("./pages/Accommodation"));
const Food = lazyWithRetry(() => import("./pages/Food"));
const Transport = lazyWithRetry(() => import("./pages/Transport"));
const Contacts = lazyWithRetry(() => import("./pages/Contacts"));
const Emergency = lazyWithRetry(() => import("./pages/Emergency"));
const Rules = lazyWithRetry(() => import("./pages/Rules"));
const Gallery = lazyWithRetry(() => import("./pages/Gallery"));
const Feedback = lazyWithRetry(() => import("./pages/Feedback"));
const Notifications = lazyWithRetry(() => import("./pages/Notifications"));
const PrivacyPolicy = lazyWithRetry(() => import("./pages/PrivacyPolicy"));
const Committee = lazyWithRetry(() => import("./pages/Committee"));
const More = lazyWithRetry(() => import("./pages/More"));
const NotFound = lazyWithRetry(() => import("./pages/NotFound"));

const AdminLogin = lazyWithRetry(() => import("@/pages/admin/Login"));
const AdminLayout = lazyWithRetry(() => import("@/layouts/AdminLayout"));
const AdminDashboard = lazyWithRetry(() => import("@/pages/admin/Dashboard"));
const AdminMatches = lazyWithRetry(() => import("@/pages/admin/ManageMatches"));
const AdminTeams = lazyWithRetry(() => import("@/pages/admin/ManageTeams"));
const AdminVenues = lazyWithRetry(() => import("@/pages/admin/ManageVenues"));
const AdminAccommodation = lazyWithRetry(() => import("@/pages/admin/ManageAccommodation"));
const AdminAnnouncements = lazyWithRetry(() => import("@/pages/admin/ManageAnnouncements"));
const AdminGallery = lazyWithRetry(() => import("@/pages/admin/ManageGallery"));
const AdminFeedback = lazyWithRetry(() => import("@/pages/admin/ManageFeedback"));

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
      retry: (failureCount, error: unknown) => {
        const status = (error as { status?: number } | null)?.status;
        if (status && status >= 400 && status < 500) {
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
        duration: 8000,
        position: "top-right",
        closeButton: true,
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
              <ErrorBoundary>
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

                  {/* Admin Routes */}
                  <Route path="/admin/login" element={<AdminLogin />} />
                  <Route path="/admin" element={<AdminLayout />}>
                    <Route path="dashboard" element={<AdminDashboard />} />
                    <Route path="matches" element={<AdminMatches />} />
                    <Route path="teams" element={<AdminTeams />} />
                    <Route path="venues" element={<AdminVenues />} />
              <Route path="accommodation" element={<AdminAccommodation />} />
                    <Route path="announcements" element={<AdminAnnouncements />} />
                    <Route path="gallery" element={<AdminGallery />} />
                    <Route path="feedback" element={<AdminFeedback />} />
                  </Route>

                  <Route path="*" element={<NotFound />} />
                </Routes>
                </Suspense>
              </ErrorBoundary>
            </BrowserRouter>
          </DataProvider>
        </AuthProvider>
      </TooltipProvider>
    </QueryClientProvider>
  );
};

export default App;
