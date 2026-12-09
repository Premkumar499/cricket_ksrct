import { useState } from "react";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { useData, type ApiMatch } from "@/context/DataContext";
import { ArrowLeft, Plus, Search, Trash2 } from "lucide-react";
import { useNavigate } from "react-router-dom";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { toast } from "sonner";
import {
  Dialog,
  DialogContent,
  DialogHeader,
  DialogTitle,
  DialogFooter,
} from "@/components/ui/dialog";
import { Badge } from "@/components/ui/badge";

export default function ManageMatches() {
  const { matches, teams, venues, addMatch, deleteMatch, updateMatch, updateMatchScore } =
    useData();
  const navigate = useNavigate();
  const [isAdding, setIsAdding] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [search, setSearch] = useState("");
  const [editingMatch, setEditingMatch] = useState<ApiMatch | null>(null);
  const [isEditOpen, setIsEditOpen] = useState(false);

  const [formData, setFormData] = useState({
    team1_id: "",
    team2_id: "",
    scheduled_date: "2026-12-17",
    session: "FN",
    venue_id: "",
    match_number: matches.length + 1,
  });

  const [scoreForm, setScoreForm] = useState({
    status: "upcoming",
    venue_id: "",
    winner_team_id: "none",
    player_of_match: "",
    result_summary: "",
    team1_score_display: "",
    team2_score_display: "",
  });

  const openEditDialog = (match: ApiMatch) => {
    setEditingMatch(match);
    setScoreForm({
      status: match.status || "upcoming",
      venue_id: match.venue_id || "tbd",
      winner_team_id: match.winner_team_id || "none",
      player_of_match: match.playerOfMatch || "",
      result_summary: match.result || match.result_summary || "",
      team1_score_display: match.team1Score || match.scores?.teamA || "",
      team2_score_display: match.team2Score || match.scores?.teamB || "",
    });
    setIsEditOpen(true);
  };

  const formatApiError = (err: Record<string, unknown>, fallback: string) => {
    const details = err?.details;
    if (Array.isArray(details) && details.length > 0) {
      return details
        .map((d) => {
          const loc = Array.isArray(d.loc) ? d.loc.slice(1).join(".") : "";
          return loc ? `${loc}: ${d.msg}` : d.msg;
        })
        .join("; ");
    }
    return (err instanceof Error ? err.message : undefined) || fallback;
  };

  const handleCreateSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (submitting) return;
    if (!formData.match_number || formData.match_number < 1 || formData.match_number > 999) {
      toast.error("Match number must be between 1 and 999");
      return;
    }
    if (!formData.scheduled_date) {
      toast.error("Please select a match date");
      return;
    }
    if (formData.team1_id && formData.team2_id && formData.team1_id === formData.team2_id) {
      toast.error("Team 1 and Team 2 cannot be the same team");
      return;
    }
    setSubmitting(true);
    try {
      await addMatch({
        match_number: Number(formData.match_number),
        scheduled_date: formData.scheduled_date,
        session: formData.session,
        venue_id: formData.venue_id && formData.venue_id !== "tbd" ? formData.venue_id : null,
        team1_id: formData.team1_id || null,
        team2_id: formData.team2_id || null,
      });
      setIsAdding(false);
      toast.success("Match scheduled successfully");
    } catch (err: unknown) {
      toast.error(formatApiError(err, "Failed to schedule match"));
    } finally {
      setSubmitting(false);
    }
  };

  const handleSaveScoreAndVenue = async () => {
    if (!editingMatch || submitting) return;
    setSubmitting(true);
    try {
      let currentVersion = editingMatch.version;
      const desiredVenueId = scoreForm.venue_id === "tbd" ? null : scoreForm.venue_id || null;
      if (desiredVenueId !== (editingMatch.venue_id || null)) {
        const updatedSchedule = await updateMatch({
          id: editingMatch.id,
          venue_id: desiredVenueId,
          version: currentVersion,
        });
        currentVersion = updatedSchedule?.version ?? currentVersion;
      }

      const res = await updateMatchScore(editingMatch.id, {
        status: scoreForm.status.toUpperCase(),
        team1_score_display: scoreForm.team1_score_display || null,
        team2_score_display: scoreForm.team2_score_display || null,
        winner_team_id:
          scoreForm.winner_team_id && scoreForm.winner_team_id !== "none"
            ? scoreForm.winner_team_id
            : null,
        result_summary: scoreForm.result_summary || null,
        player_of_match: scoreForm.player_of_match || null,
        version: currentVersion,
      });

      const advancedCount = res?.advanced_downstream_matches?.length || 0;
      toast.success(
        advancedCount > 0
          ? `Match #${editingMatch.matchNumber} updated & bracket advanced!`
          : `Match #${editingMatch.matchNumber} updated successfully`
      );
      setIsEditOpen(false);
      setEditingMatch(null);
    } catch (err: unknown) {
      toast.error(formatApiError(err, "Failed to update match"));
    } finally {
      setSubmitting(false);
    }
  };

  const handleDelete = async (id: string) => {
    if (!confirm("Are you sure you want to delete this match?")) return;
    try {
      await deleteMatch(id);
      toast.success("Match deleted");
    } catch (err: unknown) {
      toast.error((err instanceof Error ? err.message : undefined) || "Cannot delete match");
    }
  };

  const filteredMatches = matches.filter((m) => {
    if (!search.trim()) return true;
    const q = search.toLowerCase();
    return (
      String(m.matchNumber).includes(q) ||
      (m.team1 || "").toLowerCase().includes(q) ||
      (m.team2 || "").toLowerCase().includes(q) ||
      (m.date || "").toLowerCase().includes(q) ||
      (m.venue || "").toLowerCase().includes(q)
    );
  });

  return (
    <div className="space-y-6">
      <div className="flex items-center gap-4">
        <Button variant="ghost" size="icon" onClick={() => navigate("/admin/dashboard")}>
          <ArrowLeft className="h-5 w-5" />
        </Button>
        <h2 className="text-3xl font-bold tracking-tight">Manage Matches & Live Scores</h2>
      </div>

      {!isAdding ? (
        <div className="space-y-4">
          <div className="flex flex-col sm:flex-row gap-3">
            <div className="relative flex-1">
              <Search className="absolute left-3 top-1/2 -translate-y-1/2 h-4 w-4 text-muted-foreground" />
              <Input
                placeholder="Search by match #, team, date, or ground..."
                value={search}
                onChange={(e) => setSearch(e.target.value)}
                className="pl-9 bg-white"
              />
            </div>
            <Button
              onClick={() => {
                setFormData((prev) => ({ ...prev, match_number: matches.length + 1 }));
                setIsAdding(true);
              }}
              className="gap-2"
            >
              <Plus className="h-4 w-4" /> Schedule New Match
            </Button>
          </div>

          <div className="grid gap-3">
            {filteredMatches.map((match) => (
              <Card key={match.id}>
                <CardContent className="flex flex-col sm:flex-row sm:items-center justify-between gap-3 p-4">
                  <div className="space-y-1">
                    <div className="flex items-center gap-2">
                      <p className="font-semibold text-lg">
                        Match #{match.matchNumber}
                        {match.stage ? ` (${match.stage})` : ""}
                      </p>
                      <Badge
                        variant={
                          match.status === "live"
                            ? "destructive"
                            : match.status === "completed"
                            ? "default"
                            : "secondary"
                        }
                      >
                        {match.status}
                      </Badge>
                    </div>
                    <p className="text-foreground font-medium">
                      {match.team1} {match.team1Score ? `(${match.team1Score})` : ""} vs{" "}
                      {match.team2} {match.team2Score ? `(${match.team2Score})` : ""}
                    </p>
                    <p className="text-sm text-muted-foreground">
                      {match.date} • {match.session || match.time} • Ground: {match.venue}
                    </p>
                    {match.result && (
                      <p className="text-xs text-primary font-semibold">🏆 {match.result}</p>
                    )}
                  </div>
                  <div className="flex gap-2 self-end sm:self-center">
                    <Button variant="outline" size="sm" onClick={() => openEditDialog(match)}>
                      Update Score / Ground
                    </Button>
                    <Button
                      variant="ghost"
                      size="icon"
                      className="text-destructive"
                      onClick={() => handleDelete(match.id)}
                    >
                      <Trash2 className="h-4 w-4" />
                    </Button>
                  </div>
                </CardContent>
              </Card>
            ))}
            {filteredMatches.length === 0 && (
              <p className="text-center text-muted-foreground py-8">No matching fixtures found.</p>
            )}
          </div>
        </div>
      ) : (
        <Card>
          <CardHeader>
            <CardTitle>Schedule Match</CardTitle>
          </CardHeader>
          <CardContent>
            <form onSubmit={handleCreateSubmit} className="space-y-4">
              <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
                <div className="space-y-2">
                  <Label>Match No</Label>
                  <Input
                    type="number"
                    required
                    value={formData.match_number}
                    onChange={(e) =>
                      setFormData({ ...formData, match_number: Number(e.target.value) })
                    }
                  />
                </div>
                <div className="space-y-2">
                  <Label>Date</Label>
                  <Input
                    type="date"
                    required
                    value={formData.scheduled_date}
                    onChange={(e) => setFormData({ ...formData, scheduled_date: e.target.value })}
                  />
                </div>
                <div className="space-y-2">
                  <Label>Session</Label>
                  <Select
                    value={formData.session}
                    onValueChange={(val) => setFormData({ ...formData, session: val })}
                  >
                    <SelectTrigger>
                      <SelectValue />
                    </SelectTrigger>
                    <SelectContent>
                      <SelectItem value="FN">Morning (8:00 AM - 11:00 AM)</SelectItem>
                      <SelectItem value="AN">Afternoon (1:00 PM - 4:00 PM)</SelectItem>
                    </SelectContent>
                  </Select>
                </div>
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
                <div className="space-y-2">
                  <Label>Team 1</Label>
                  <Select
                    value={formData.team1_id}
                    onValueChange={(val) => setFormData({ ...formData, team1_id: val })}
                  >
                    <SelectTrigger>
                      <SelectValue placeholder="Select Team 1" />
                    </SelectTrigger>
                    <SelectContent>
                      {teams.map((t) => (
                        <SelectItem key={t.id} value={t.id} disabled={t.id === formData.team2_id}>
                          {t.name}
                        </SelectItem>
                      ))}
                    </SelectContent>
                  </Select>
                </div>
                <div className="space-y-2">
                  <Label>Team 2</Label>
                  <Select
                    value={formData.team2_id}
                    onValueChange={(val) => setFormData({ ...formData, team2_id: val })}
                  >
                    <SelectTrigger>
                      <SelectValue placeholder="Select Team 2" />
                    </SelectTrigger>
                    <SelectContent>
                      {teams.map((t) => (
                        <SelectItem key={t.id} value={t.id} disabled={t.id === formData.team1_id}>
                          {t.name}
                        </SelectItem>
                      ))}
                    </SelectContent>
                  </Select>
                </div>
              </div>

              <div className="space-y-2">
                <Label>Ground / Venue</Label>
                <Select
                  value={formData.venue_id || "tbd"}
                  onValueChange={(val) => setFormData({ ...formData, venue_id: val })}
                >
                  <SelectTrigger>
                    <SelectValue placeholder="Assign Ground" />
                  </SelectTrigger>
                  <SelectContent>
                    <SelectItem value="tbd">TBD (Assign Later)</SelectItem>
                    {venues.map((v) => (
                      <SelectItem key={v.id} value={v.id}>
                        {v.name}
                      </SelectItem>
                    ))}
                  </SelectContent>
                </Select>
              </div>

              <div className="flex gap-2 pt-4">
                <Button
                  type="button"
                  variant="outline"
                  className="flex-1"
                  onClick={() => setIsAdding(false)}
                >
                  Cancel
                </Button>
                <Button type="submit" className="flex-1" disabled={submitting}>
                  {submitting ? "Saving..." : "Save Match"}
                </Button>
              </div>
            </form>
          </CardContent>
        </Card>
      )}

      <Dialog open={isEditOpen} onOpenChange={setIsEditOpen}>
        <DialogContent className="max-w-lg">
          <DialogHeader>
            <DialogTitle>
              Update Match #{editingMatch?.matchNumber} ({editingMatch?.team1} vs{" "}
              {editingMatch?.team2})
            </DialogTitle>
          </DialogHeader>
          {editingMatch && (
            <div className="space-y-4">
              <div className="grid grid-cols-2 gap-4">
                <div className="space-y-2">
                  <Label>Match Status</Label>
                  <Select
                    value={scoreForm.status}
                    onValueChange={(val) => setScoreForm({ ...scoreForm, status: val })}
                  >
                    <SelectTrigger>
                      <SelectValue />
                    </SelectTrigger>
                    <SelectContent>
                      <SelectItem value="upcoming">Upcoming</SelectItem>
                      <SelectItem value="live">Live</SelectItem>
                      <SelectItem value="completed">Completed</SelectItem>
                    </SelectContent>
                  </Select>
                </div>

                <div className="space-y-2">
                  <Label>Assigned Ground</Label>
                  <Select
                    value={scoreForm.venue_id || "tbd"}
                    onValueChange={(val) => setScoreForm({ ...scoreForm, venue_id: val })}
                  >
                    <SelectTrigger>
                      <SelectValue />
                    </SelectTrigger>
                    <SelectContent>
                      <SelectItem value="tbd">TBD</SelectItem>
                      {venues.map((v) => (
                        <SelectItem key={v.id} value={v.id}>
                          {v.name}
                        </SelectItem>
                      ))}
                    </SelectContent>
                  </Select>
                </div>
              </div>

              <div className="space-y-2">
                <Label>Match Winner (Auto-advances Knockout Bracket on Completed)</Label>
                <Select
                  value={scoreForm.winner_team_id}
                  onValueChange={(val) => setScoreForm({ ...scoreForm, winner_team_id: val })}
                >
                  <SelectTrigger>
                    <SelectValue placeholder="Select Winner" />
                  </SelectTrigger>
                  <SelectContent>
                    <SelectItem value="none">Pending / Draw / No Result</SelectItem>
                    {editingMatch.team1_id && (
                      <SelectItem value={editingMatch.team1_id}>{editingMatch.team1}</SelectItem>
                    )}
                    {editingMatch.team2_id && (
                      <SelectItem value={editingMatch.team2_id}>{editingMatch.team2}</SelectItem>
                    )}
                  </SelectContent>
                </Select>
              </div>

              <div className="grid grid-cols-2 gap-4 border-t pt-4">
                <div className="space-y-2">
                  <Label className="truncate block">{editingMatch.team1} Score</Label>
                  <Input
                    value={scoreForm.team1_score_display}
                    onChange={(e) =>
                      setScoreForm({ ...scoreForm, team1_score_display: e.target.value })
                    }
                    placeholder="e.g. 148/7 (20.0)"
                  />
                </div>
                <div className="space-y-2">
                  <Label className="truncate block">{editingMatch.team2} Score</Label>
                  <Input
                    value={scoreForm.team2_score_display}
                    onChange={(e) =>
                      setScoreForm({ ...scoreForm, team2_score_display: e.target.value })
                    }
                    placeholder="e.g. 152/4 (18.4)"
                  />
                </div>
              </div>

              <div className="space-y-2">
                <Label>Result Summary</Label>
                <Input
                  value={scoreForm.result_summary}
                  onChange={(e) => setScoreForm({ ...scoreForm, result_summary: e.target.value })}
                  placeholder="e.g. Annamalai University won by 6 wickets"
                />
              </div>

              <div className="space-y-2">
                <Label>Player of the Match</Label>
                <Input
                  value={scoreForm.player_of_match}
                  onChange={(e) => setScoreForm({ ...scoreForm, player_of_match: e.target.value })}
                  placeholder="Player Name"
                />
              </div>

              <DialogFooter className="gap-2">
                <Button variant="outline" onClick={() => setIsEditOpen(false)}>
                  Cancel
                </Button>
                <Button onClick={handleSaveScoreAndVenue} disabled={submitting}>
                  {submitting ? "Saving..." : "Save Changes"}
                </Button>
              </DialogFooter>
            </div>
          )}
        </DialogContent>
      </Dialog>
    </div>
  );
}
