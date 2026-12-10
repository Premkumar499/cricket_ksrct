import { Card } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Phone, Mail } from "lucide-react";

interface Contact {
  name: string;
  role: string;
  phone: string;
  email?: string;
}

interface ContactCardProps {
  contact: Contact;
}

const ContactCard = ({ contact }: ContactCardProps) => {
  return (
    <Card className="p-3 sm:p-4 bg-card shadow-sm h-full">
      <div className="flex flex-col sm:flex-row sm:items-start justify-between gap-2.5 h-full">
        <div className="min-w-0">
          <h3 className="font-semibold text-xs sm:text-base text-foreground leading-tight">{contact.name}</h3>
          <p className="text-[11px] sm:text-sm text-muted-foreground mt-0.5 leading-snug">{contact.role}</p>
        </div>
        <div className="flex gap-2 shrink-0">
          <Button
            variant="outline"
            size="icon"
            className="h-8 w-8 sm:h-10 sm:w-10"
            asChild
          >
            <a href={`tel:${contact.phone}`}>
              <Phone className="h-3.5 w-3.5 sm:h-4 sm:w-4 text-primary" />
            </a>
          </Button>
          {contact.email && (
            <Button
              variant="outline"
              size="icon"
              className="h-8 w-8 sm:h-10 sm:w-10"
              asChild
            >
              <a href={`mailto:${contact.email}`}>
                <Mail className="h-3.5 w-3.5 sm:h-4 sm:w-4 text-primary" />
              </a>
            </Button>
          )}
        </div>
      </div>
    </Card>
  );
};

export default ContactCard;
