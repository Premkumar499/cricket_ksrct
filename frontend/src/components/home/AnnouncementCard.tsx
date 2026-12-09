import { Megaphone, X } from "lucide-react";
import { useState } from "react";
import { motion, AnimatePresence } from "framer-motion";
import { Card, CardContent } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { useAnnouncements } from "@/hooks/useAnnouncements";

const AnnouncementCard = () => {
  const [isVisible, setIsVisible] = useState(true);
  const { announcements } = useAnnouncements();
  const latest = announcements[0];

  if (!isVisible || !latest) return null;

  return (
    <AnimatePresence>
      <motion.div
        initial={{ opacity: 0, y: 20 }}
        animate={{ opacity: 1, y: 0 }}
        exit={{ opacity: 0, y: -20 }}
        className="max-w-7xl mx-auto px-4 mt-6 mb-8 relative z-20"
      >
        <Card className="bg-white/40 dark:bg-black/20 backdrop-blur-md border-white/20 dark:border-white/10 border-l-4 border-l-blue-600 rounded-2xl shadow-sm">
          <CardContent className="p-4 flex items-start gap-4">
            <div className="bg-blue-100 p-2 rounded-full mt-1">
              <Megaphone className="h-5 w-5 text-blue-600" />
            </div>
            <div className="flex-1">
              <h3 className="font-semibold text-blue-900 text-lg">{latest.title}</h3>
              <p className="text-blue-700 mt-1 whitespace-pre-line">{latest.message}</p>
            </div>
            <Button
              variant="ghost"
              size="icon"
              className="text-blue-500 hover:text-blue-700 -mt-1 -mr-2"
              onClick={() => setIsVisible(false)}
            >
              <X className="h-4 w-4" />
            </Button>
          </CardContent>
        </Card>
      </motion.div>
    </AnimatePresence>
  );
};

export default AnnouncementCard;
