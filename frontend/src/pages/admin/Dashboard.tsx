import { Link } from "react-router-dom";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Users, Megaphone, Trophy, MapPin, MessageSquare, Image as ImageIcon } from "lucide-react";
import { useData } from "@/context/data-context";

export default function AdminDashboard() {
  const { teams = [], matches = [], venues = [], galleryImages = [], feedback = [] } = useData();
  const completedCount = matches.filter((m) => m.status === "completed").length;
  const liveCount = matches.filter((m) => m.status === "live").length;

  const cards = [
    {
      title: "Matches & Live Scoring",
      value: `${matches.length}`,
      sub: `${liveCount} live • ${completedCount} completed`,
      path: "/admin/matches",
      icon: Trophy,
    },
    {
      title: "Total Teams",
      value: `${teams.length}`,
      sub: "Manage participating universities & rosters",
      path: "/admin/teams",
      icon: Users,
    },
    {
      title: "Venues & Grounds",
      value: `${venues.length}`,
      sub: "Manage grounds, maps & photos",
      path: "/admin/venues",
      icon: MapPin,
    },
    {
      title: "Announcements",
      value: "Live Alerts",
      sub: "Publish home & notification alerts",
      path: "/admin/announcements",
      icon: Megaphone,
    },
    {
      title: "Photo Gallery",
      value: `${galleryImages.length}`,
      sub: "Upload WebP tournament photos",
      path: "/admin/gallery",
      icon: ImageIcon,
    },
    {
      title: "Participant Feedback",
      value: `${feedback.length}`,
      sub: "Review & resolve support inquiries",
      path: "/admin/feedback",
      icon: MessageSquare,
    },
  ];

  return (
    <div className="space-y-8">
      <div>
        <h2 className="text-3xl font-bold tracking-tight">Dashboard</h2>
        <p className="text-muted-foreground">
          South Zone Inter-University Men's Cricket 2026–27 Administration
        </p>
      </div>

      <div className="grid grid-cols-2 lg:grid-cols-3 gap-3 sm:gap-4">
        {cards.map((c) => {
          const Icon = c.icon;
          return (
            <Link key={c.path} to={c.path}>
              <Card className=" transition-shadow cursor-pointer h-full">
                <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
                  <CardTitle className="text-sm font-medium">{c.title}</CardTitle>
                  <Icon className="h-4 w-4 text-muted-foreground" />
                </CardHeader>
                <CardContent>
                  <div className="text-2xl font-bold">{c.value}</div>
                  <p className="text-xs text-muted-foreground">{c.sub}</p>
                </CardContent>
              </Card>
            </Link>
          );
        })}
      </div>
    </div>
  );
}
