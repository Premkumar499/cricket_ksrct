import AppLayout from "@/components/layout/AppLayout";
import { Card, CardContent } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import { Calendar, Megaphone } from "lucide-react";
import { useAnnouncements } from "@/hooks/useAnnouncements";

const Notifications = () => {
  const { announcements } = useAnnouncements();

  return (
    <AppLayout>
      <div className="container mx-auto px-4 py-4 sm:py-8 animate-fade-in">
        <div className="flex items-center gap-2.5 sm:gap-3 mb-4 sm:mb-8">
          <div className="bg-primary/10 p-2 sm:p-3 rounded-full">
            <Megaphone className="h-5 w-5 sm:h-6 sm:w-6 text-primary" />
          </div>
          <h1 className="text-xl sm:text-3xl font-bold text-gray-900">Notifications</h1>
        </div>

        <div className="space-y-3 sm:space-y-4 max-w-4xl mx-auto">
          {announcements.map((notification) => (
            <Card
              key={notification.id}
              className={`border-l-4 ${
                notification.type === "important"
                  ? "border-l-red-500"
                  : notification.type === "update"
                  ? "border-l-amber-500"
                  : "border-l-blue-500"
              } shadow-sm transition-shadow`}
            >
              <CardContent className="p-4 sm:p-6">
                <div className="flex justify-between items-start mb-1.5 sm:mb-2">
                  <div className="flex gap-2 items-center">
                    <Badge
                      variant="secondary"
                      className="bg-blue-100 text-blue-700 capitalize text-[10px] sm:text-xs px-2 py-0.5"
                    >
                      {notification.type}
                    </Badge>
                    <span className="text-[11px] sm:text-xs text-muted-foreground flex items-center gap-1">
                      <Calendar className="h-3 w-3" />
                      {new Date(notification.timestamp).toLocaleString()}
                    </span>
                  </div>
                </div>
                <h3 className="text-sm sm:text-lg font-semibold text-gray-900 mb-1 sm:mb-2">{notification.title}</h3>
                <p className="text-xs sm:text-base text-gray-600 leading-relaxed text-justify whitespace-pre-line">
                  {notification.message}
                </p>
              </CardContent>
            </Card>
          ))}
        </div>
      </div>
    </AppLayout>
  );
};

export default Notifications;
