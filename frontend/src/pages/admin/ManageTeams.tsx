import { useState } from "react";
import { useData } from "@/context/DataContext";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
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
  DialogHeader,
  DialogTitle,
  DialogTrigger,
} from "@/components/ui/dialog";
import { Label } from "@/components/ui/label";
import { Plus, Trash2, Edit } from "lucide-react";
import { toast } from "sonner";
import { resolveMediaUrl } from "@/lib/apiClient";

export default function ManageTeams() {
  const { teams, createTeam, updateTeam, deleteTeam } = useData();
  const [isOpen, setIsOpen] = useState(false);
  const [isEditing, setIsEditing] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [currentTeam, setCurrentTeam] = useState<Record<string, unknown>>({
    name: "",
    shortName: "",
    pool: "A",
    logo: "",
    captain: "",
    manager: "",
    coach: "",
    players: [],
  });

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!currentTeam.name || !currentTeam.shortName) {
      toast.error("Name and Short Name are required");
      return;
    }
    if (submitting) return;
    setSubmitting(true);
    try {
      const payload = {
        name: currentTeam.name,
        short_name: currentTeam.shortName,
        pool: (currentTeam.pool || "A").replace("Pool ", ""),
        logo_url:
          currentTeam.logo && currentTeam.logo.startsWith("http") ? currentTeam.logo : null,
        captain_name: currentTeam.captain || null,
        manager_name: currentTeam.manager || null,
        coach_name: currentTeam.coach || null,
        players: (currentTeam.players || []).filter((p: string) => p.trim() !== ""),
      };

      if (isEditing && currentTeam.id) {
        await updateTeam(currentTeam.id, payload);
        toast.success("Team updated successfully");
      } else {
        await createTeam(payload);
        toast.success("Team added successfully");
      }
      setIsOpen(false);
      resetForm();
    } catch (err: unknown) {
      toast.error((err instanceof Error ? err.message : undefined) || "Failed to save team");
    } finally {
      setSubmitting(false);
    }
  };

  const handleEdit = (team) => {
    setCurrentTeam({
      ...team,
      shortName: team.shortName || team.short_name || "",
      pool: (team.pool || "A").replace("Pool ", ""),
      captain: team.captain || team.captain_name || "",
      manager: team.manager || team.manager_name || "",
      coach: team.coach || team.coach_name || "",
      logo: team.logo_url || "",
      players: team.players || [],
    });
    setIsEditing(true);
    setIsOpen(true);
  };

  const handleDelete = async (id: string) => {
    if (!confirm("Are you sure you want to delete this team?")) return;
    try {
      await deleteTeam(id);
      toast.success("Team deleted");
    } catch (err: unknown) {
      toast.error((err instanceof Error ? err.message : undefined) || "Cannot delete team");
    }
  };

  const resetForm = () => {
    setCurrentTeam({
      name: "",
      shortName: "",
      pool: "A",
      logo: "",
      captain: "",
      manager: "",
      coach: "",
      players: [],
    });
    setIsEditing(false);
  };

  const isImageUrl = (logo?: string | null) =>
    Boolean(logo && (logo.startsWith("http://") || logo.startsWith("https://") || logo.startsWith("/media/")));

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <h2 className="text-3xl font-bold tracking-tight">Manage Teams ({teams.length})</h2>
        <Dialog
          open={isOpen}
          onOpenChange={(open) => {
            setIsOpen(open);
            if (!open) resetForm();
          }}
        >
          <DialogTrigger asChild>
            <Button>
              <Plus className="mr-2 h-4 w-4" /> Add Team
            </Button>
          </DialogTrigger>
          <DialogContent>
            <DialogHeader>
              <DialogTitle>{isEditing ? "Edit Team" : "Add New Team"}</DialogTitle>
            </DialogHeader>
            <form onSubmit={handleSubmit} className="space-y-4">
              <div className="space-y-2">
                <Label htmlFor="name">University / Team Name</Label>
                <Input
                  id="name"
                  value={currentTeam.name}
                  onChange={(e) => setCurrentTeam({ ...currentTeam, name: e.target.value })}
                  placeholder="e.g. Anna University, Chennai"
                />
              </div>
              <div className="grid grid-cols-2 gap-4">
                <div className="space-y-2">
                  <Label htmlFor="shortName">Short Name</Label>
                  <Input
                    id="shortName"
                    value={currentTeam.shortName}
                    onChange={(e) => setCurrentTeam({ ...currentTeam, shortName: e.target.value })}
                    placeholder="e.g. AUC"
                  />
                </div>
                <div className="space-y-2">
                  <Label htmlFor="pool">Pool</Label>
                  <select
                    id="pool"
                    value={currentTeam.pool}
                    onChange={(e) => setCurrentTeam({ ...currentTeam, pool: e.target.value })}
                    className="flex h-10 w-full rounded-md border border-input bg-background px-3 py-2 text-sm"
                  >
                    <option value="A">Pool A</option>
                    <option value="B">Pool B</option>
                    <option value="C">Pool C</option>
                    <option value="D">Pool D</option>
                  </select>
                </div>
              </div>
              <div className="grid grid-cols-2 gap-4">
                <div className="space-y-2">
                  <Label htmlFor="captain">Captain</Label>
                  <Input
                    id="captain"
                    value={currentTeam.captain}
                    onChange={(e) => setCurrentTeam({ ...currentTeam, captain: e.target.value })}
                    placeholder="Captain Name"
                  />
                </div>
                <div className="space-y-2">
                  <Label htmlFor="coach">Coach</Label>
                  <Input
                    id="coach"
                    value={currentTeam.coach}
                    onChange={(e) => setCurrentTeam({ ...currentTeam, coach: e.target.value })}
                    placeholder="Coach Name"
                  />
                </div>
              </div>
              <div className="space-y-2">
                <Label htmlFor="manager">Team Manager</Label>
                <Input
                  id="manager"
                  value={currentTeam.manager}
                  onChange={(e) => setCurrentTeam({ ...currentTeam, manager: e.target.value })}
                  placeholder="Manager Name"
                />
              </div>
              <div className="space-y-2">
                <Label htmlFor="players">Player List (One per line)</Label>
                <Textarea
                  id="players"
                  rows={5}
                  value={currentTeam.players?.join("\n")}
                  onChange={(e) =>
                    setCurrentTeam({ ...currentTeam, players: e.target.value.split("\n") })
                  }
                  placeholder={"Player 1\nPlayer 2\n..."}
                />
              </div>
              <Button type="submit" className="w-full" disabled={submitting}>
                {submitting ? "Saving..." : isEditing ? "Update Team" : "Create Team"}
              </Button>
            </form>
          </DialogContent>
        </Dialog>
      </div>

      <div className="rounded-md border bg-white">
        <Table>
          <TableHeader>
            <TableRow>
              <TableHead>Badge</TableHead>
              <TableHead>Name</TableHead>
              <TableHead>Pool</TableHead>
              <TableHead>Short</TableHead>
              <TableHead>Captain</TableHead>
              <TableHead className="text-right">Actions</TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            {teams.length === 0 ? (
              <TableRow>
                <TableCell colSpan={6} className="text-center py-8 text-muted-foreground">
                  No teams found. Add one to get started.
                </TableCell>
              </TableRow>
            ) : (
              teams.map((team) => (
                <TableRow key={team.id}>
                  <TableCell>
                    {isImageUrl(team.logo_url || team.logo) ? (
                      <img
                        src={resolveMediaUrl(team.logo_url || team.logo)}
                        alt={team.shortName}
                        className="h-8 w-8 rounded-full object-cover"
                      />
                    ) : (
                      <div className="h-8 w-8 rounded-full bg-primary/10 text-primary flex items-center justify-center text-xs font-bold">
                        {(team.shortName || team.short_name || "🏏").slice(0, 3)}
                      </div>
                    )}
                  </TableCell>
                  <TableCell className="font-medium">{team.name}</TableCell>
                  <TableCell>{team.pool ? `Pool ${String(team.pool).replace("Pool ", "")}` : "-"}</TableCell>
                  <TableCell>{team.shortName || team.short_name}</TableCell>
                  <TableCell>{team.captain || team.captain_name || "-"}</TableCell>
                  <TableCell className="text-right space-x-2">
                    <Button variant="ghost" size="icon" onClick={() => handleEdit(team)}>
                      <Edit className="h-4 w-4" />
                    </Button>
                    <Button
                      variant="ghost"
                      size="icon"
                      className="text-destructive"
                      onClick={() => handleDelete(team.id)}
                    >
                      <Trash2 className="h-4 w-4" />
                    </Button>
                  </TableCell>
                </TableRow>
              ))
            )}
          </TableBody>
        </Table>
      </div>
    </div>
  );
}
