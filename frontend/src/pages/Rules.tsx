import { useState } from "react";
import AppLayout from "@/components/layout/AppLayout";
import { Card } from "@/components/ui/card";
import {
  Accordion,
  AccordionContent,
  AccordionItem,
  AccordionTrigger,
} from "@/components/ui/accordion";
import {
  BookOpen,
  Users,
  FileText,
  BadgeIndianRupee,
  Gavel,
  Home,
  Edit2,
  Save,
  X,
  Bus,
  Coffee,
} from "lucide-react";
import { Button } from "@/components/ui/button";
import { Textarea } from "@/components/ui/textarea";
import { toast } from "sonner";
import { useData } from "@/context/data-context";
import type { RuleSectionItem } from "@/types/api";

const ICON_MAP: Record<string, React.ComponentType<{ className?: string }>> = {
  BookOpen,
  Home,
  Bus,
  Coffee,
  Gavel,
  BadgeIndianRupee,
  FileText,
  Users,
};

const FALLBACK_RULES: RuleSectionItem[] = [
  {
    id: "general",
    icon_name: "BookOpen",
    title: "I. General Instructions - Registration & Reporting",
    items: [
      "Reporting: Participation in the Managers' Meeting is required on 16.12.2026 (Wednesday) at 11:00 AM at Conference Hall - KSRCT.",
      "Time Management: Teams are required to report at least 45 minutes before the scheduled start time.",
      "Discipline: All players and officials must maintain strict discipline on and off the field throughout the tournament.",
    ],
  },
  {
    id: "accommodation",
    icon_name: "Home",
    title: "II. Accommodation Guidelines",
    items: [
      "Hostel accommodation will be provided for participating teams and managers from 15.12.2026 evening onwards.",
      "Teams must vacate the accommodation rooms promptly after their final match.",
      "Any damage to hostel property will be charged to the respective university team.",
    ],
  },
  {
    id: "transport",
    icon_name: "Bus",
    title: "III. Transport & Travel",
    items: [
      "Pick-up from Erode Railway Station or Tiruchengode Bus Stand can be arranged upon prior request.",
      "Free transportation will be provided between the accommodation venue and match grounds.",
    ],
  },
  {
    id: "food",
    icon_name: "Coffee",
    title: "IV. Food & Refreshments",
    items: [
      "Boarding arrangements are available on a payment basis at the KSRCT Mess / Dining Hall.",
      "Food tokens must be obtained in advance at the venue (Breakfast: Rs. 100/-, Lunch: Rs. 150/-, Dinner: Rs. 100/-).",
    ],
  },
  {
    id: "match-rules",
    icon_name: "Gavel",
    title: "V. Match & Ground Rules",
    items: [
      "All matches will be played on matting wickets using 4-piece cricket balls (SF Yarker / SG).",
      "Matches will be conducted in two sessions: Forenoon (8:00 AM) and Afternoon (1:00 PM).",
      "Umpires' decisions are final and binding; protests, if any, must be submitted in writing within 1 hour of match completion.",
    ],
  },
  {
    id: "eligibility",
    icon_name: "FileText",
    title: "VI. Eligibility & Documents",
    items: [
      "Teams must submit the AIU Eligibility Proforma, University ID cards, and bona fide certificates during registration.",
      "Only bona fide full-time students meeting AIU age and academic eligibility criteria are permitted to participate.",
    ],
  },
];

const Rules = () => {
  const { ruleSections, saveRuleSection } = useData();
  const isAdmin = false;
  const [editingId, setEditingId] = useState<string | null>(null);
  const [editContent, setEditContent] = useState<string>("");

  const sections = ruleSections.length > 0 ? ruleSections : FALLBACK_RULES;

  const handleStartEdit = (section: RuleSectionItem) => {
    setEditingId(section.id ?? section.slug ?? null);
    setEditContent((section.items || []).join("\n"));
  };

  const handleSaveEdit = async () => {
    if (!editingId) return;
    try {
      const items = editContent
        .split("\n")
        .map((line) => line.trim())
        .filter((line) => line !== "");
      await saveRuleSection(editingId, items);
      setEditingId(null);
      toast.success("Rules section updated");
    } catch (err: unknown) {
      toast.error((err instanceof Error ? err.message : undefined) || "Failed to update rules");
    }
  };

  return (
    <AppLayout>
      <div className="p-4 space-y-4 pb-20">
        <h1 className="text-2xl font-bold text-foreground flex items-center gap-2">
          <BookOpen className="h-6 w-6 text-primary" />
          Rules & Guidelines
        </h1>

        <Card className="p-5 bg-primary/10 border-primary/20 backdrop-blur-sm border-l-4 border-l-primary shadow-sm">
          <p className="text-sm text-foreground font-medium leading-relaxed text-justify">
            All participants are expected to read and follow these guidelines. Violation of rules
            may result in penalties or disqualification.
          </p>
        </Card>

        <Accordion type="single" collapsible className="w-full space-y-3">
          {sections.map((section) => {
            const IconComp = (section.icon_name ? ICON_MAP[section.icon_name] : undefined) || BookOpen;
            const sectionKey = section.id ?? section.slug ?? section.title;
            return (
              <AccordionItem
                key={sectionKey}
                value={sectionKey}
                className="glass-card border border-border/50 rounded-xl overflow-hidden shadow-sm"
              >
                <div className="flex items-center justify-between pr-4 transition-colors">
                  <AccordionTrigger className="px-5 py-4 flex-1">
                    <div className="flex items-center gap-3 text-left">
                      <div className="p-2 bg-secondary/10 rounded-lg">
                        <IconComp className="h-5 w-5 text-secondary" />
                      </div>
                      <span className="font-bold text-foreground text-base tracking-tight">
                        {section.title}
                      </span>
                    </div>
                  </AccordionTrigger>

                  {isAdmin && editingId !== section.id && (
                    <Button
                      size="icon"
                      variant="ghost"
                      className="h-8 w-8"
                      onClick={(e) => {
                        e.stopPropagation();
                        handleStartEdit(section);
                      }}
                    >
                      <Edit2 className="h-4 w-4 text-primary" />
                    </Button>
                  )}
                </div>

                <AccordionContent className="px-5 pb-5">
                  {editingId === section.id ? (
                    <div className="space-y-3 pt-2">
                      <Textarea
                        value={editContent}
                        onChange={(e) => setEditContent(e.target.value)}
                        className="min-h-[150px]"
                      />
                      <div className="flex justify-end gap-2">
                        <Button size="sm" variant="outline" onClick={() => setEditingId(null)}>
                          <X className="h-4 w-4 mr-1" /> Cancel
                        </Button>
                        <Button size="sm" onClick={handleSaveEdit}>
                          <Save className="h-4 w-4 mr-1" /> Save
                        </Button>
                      </div>
                    </div>
                  ) : (
                    <ul className="space-y-3 pt-2">
                      {(section.items || []).map((item: string, index: number) => (
                        <li key={index} className="flex items-start gap-3 text-sm">
                          <span className="h-5 w-5 bg-primary text-primary-foreground rounded-full flex items-center justify-center text-[10px] font-bold flex-shrink-0 mt-0.5">
                            {index + 1}
                          </span>
                          <span className="text-muted-foreground leading-relaxed text-justify">
                            {item}
                          </span>
                        </li>
                      ))}
                    </ul>
                  )}
                </AccordionContent>
              </AccordionItem>
            );
          })}
        </Accordion>
      </div>
    </AppLayout>
  );
};

export default Rules;
