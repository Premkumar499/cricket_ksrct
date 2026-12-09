import { useState } from "react";
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import {
  Sheet,
  SheetContent,
  SheetDescription,
  SheetHeader,
  SheetTitle,
} from "@/components/ui/sheet";
import { useData } from "@/context/DataContext";
import {
  ArrowLeft,
  Edit,
  Calendar,
  CalendarDays,
  MapPin,
  Building,
  Hotel,
  Utensils,
  Bus,
  Phone,
  AlertTriangle,
  Trophy,
  Users,
  BookOpen,
  Image as ImageIcon,
  MessageSquare,
  Star,
  Settings,
} from "lucide-react";
import { useNavigate } from "react-router-dom";
import { toast } from "sonner";
import {
  AccommodationManager,
  FoodManager,
  TransportManager,
} from "./components/ContentManagers";

const IconMap: { [key: string]: any } = {
  Calendar,
  CalendarDays,
  MapPin,
  Building,
  Hotel,
  Utensils,
  Bus,
  Phone,
  AlertTriangle,
  Trophy,
  Users,
  BookOpen,
  Image: ImageIcon,
  MessageSquare,
};

export default function ManageQuickLinks() {
  const { quickLinks, saveQuickLink } = useData();
  const navigate = useNavigate();
  const [editingLink, setEditingLink] = useState<any>(null);
  const [isDialogOpen, setIsDialogOpen] = useState(false);

  const [selectedPath, setSelectedPath] = useState<string | null>(null);
  const [isSheetOpen, setIsSheetOpen] = useState(false);

  const [label, setLabel] = useState("");
  const [path, setPath] = useState("");

  const handleEditClick = (link: any) => {
    setEditingLink(link);
    setLabel(link.label);
    setPath(link.path);
    setIsDialogOpen(true);
  };

  const handleManageContent = (link: any) => {
    if (link.path === "/schedule" || link.path === "/results") {
      navigate("/admin/matches");
      return;
    }
    if (link.path === "/venue") {
      navigate("/admin/venues");
      return;
    }
    if (link.path === "/teams") {
      navigate("/admin/teams");
      return;
    }
    if (link.path === "/gallery") {
      navigate("/admin/gallery");
      return;
    }
    if (link.path === "/feedback") {
      navigate("/admin/feedback");
      return;
    }
    if (link.path === "/rules") {
      navigate("/rules");
      return;
    }

    setSelectedPath(link.path);
    setIsSheetOpen(true);
  };

  const handleSave = async () => {
    if (!editingLink) return;
    try {
      await saveQuickLink(editingLink.id, { label, path });
      setIsDialogOpen(false);
      toast.success("Quick access link updated successfully");
    } catch (err: any) {
      toast.error(err?.message || "Failed to update quick link");
    }
  };

  const renderContentManager = () => {
    switch (selectedPath) {
      case "/accommodation":
        return <AccommodationManager />;
      case "/food":
        return <FoodManager />;
      case "/transport":
        return <TransportManager />;
      default:
        return (
          <div className="p-4 text-center text-muted-foreground">
            Managed directly via database directory configuration.
          </div>
        );
    }
  };

  const getLinkTitle = () => {
    return quickLinks.find((q: any) => q.path === selectedPath)?.label || "Content";
  };

  return (
    <div className="space-y-6">
      <div className="flex items-center gap-4">
        <Button variant="ghost" size="icon" onClick={() => navigate("/admin/dashboard")}>
          <ArrowLeft className="h-5 w-5" />
        </Button>
        <h2 className="text-3xl font-bold tracking-tight">Manage Quick Access</h2>
      </div>

      <Card>
        <CardHeader>
          <CardTitle>Home Page Shortcuts</CardTitle>
          <CardDescription>
            Customize home page quick access buttons or manage the data behind them.
          </CardDescription>
        </CardHeader>
        <CardContent>
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Icon</TableHead>
                <TableHead>Label</TableHead>
                <TableHead>Link Path</TableHead>
                <TableHead className="text-right">Actions</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {quickLinks.map((link: any) => {
                const IconComponent = IconMap[link.iconName] || Star;
                return (
                  <TableRow key={link.id}>
                    <TableCell>
                      <div className={`p-2 rounded-lg inline-flex ${link.color}`}>
                        <IconComponent className="h-5 w-5" />
                      </div>
                    </TableCell>
                    <TableCell className="font-medium">{link.label}</TableCell>
                    <TableCell className="text-muted-foreground font-mono text-sm">
                      {link.path}
                    </TableCell>
                    <TableCell className="text-right">
                      <div className="flex justify-end gap-2">
                        <Button
                          variant="outline"
                          size="sm"
                          onClick={() => handleManageContent(link)}
                        >
                          <Settings className="h-4 w-4 mr-2" />
                          Manage Data
                        </Button>
                        <Button variant="ghost" size="sm" onClick={() => handleEditClick(link)}>
                          <Edit className="h-4 w-4 mr-2" />
                          Link
                        </Button>
                      </div>
                    </TableCell>
                  </TableRow>
                );
              })}
            </TableBody>
          </Table>
        </CardContent>
      </Card>

      <Dialog open={isDialogOpen} onOpenChange={setIsDialogOpen}>
        <DialogContent>
          <DialogHeader>
            <DialogTitle>Edit Link Details</DialogTitle>
            <DialogDescription>Update the label and destination path.</DialogDescription>
          </DialogHeader>
          <div className="space-y-4 py-4">
            <div className="space-y-2">
              <Label>Label</Label>
              <Input value={label} onChange={(e) => setLabel(e.target.value)} />
            </div>
            <div className="space-y-2">
              <Label>Path / URL</Label>
              <Input value={path} onChange={(e) => setPath(e.target.value)} />
            </div>
          </div>
          <DialogFooter>
            <Button variant="outline" onClick={() => setIsDialogOpen(false)}>
              Cancel
            </Button>
            <Button onClick={handleSave}>Save Changes</Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>

      <Sheet open={isSheetOpen} onOpenChange={setIsSheetOpen}>
        <SheetContent side="right" className="min-w-[400px] sm:min-w-[540px] overflow-y-auto">
          <SheetHeader>
            <SheetTitle>Manage {getLinkTitle()}</SheetTitle>
            <SheetDescription>Add, edit, or remove entries for {getLinkTitle()}.</SheetDescription>
          </SheetHeader>
          <div className="mt-8">{renderContentManager()}</div>
        </SheetContent>
      </Sheet>
    </div>
  );
}
