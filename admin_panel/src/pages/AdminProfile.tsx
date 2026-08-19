import { ArrowLeft, Mail, Phone, Calendar, Award, Briefcase, Shield, MapPin } from "lucide-react";
import { useNavigate } from "react-router-dom";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import DashboardLayout from "@/components/layout/DashboardLayout";
import { admin } from "@/data/dummyData";

const AdminProfile = () => {
  const navigate = useNavigate();

  return (
    <DashboardLayout title="Admin Profile" subtitle="Your account information">
      <Button
        variant="ghost"
        className="mb-6 hover:bg-primary/10 transition-colors"
        onClick={() => navigate(-1)}
      >
        <ArrowLeft className="w-4 h-4 mr-2" />
        Back
      </Button>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Profile Card */}
        <Card className="lg:col-span-1 hover:shadow-lg transition-shadow duration-300">
          <CardContent className="pt-6">
            <div className="flex flex-col items-center text-center">
              <div className="w-40 h-40 rounded-full bg-primary flex items-center justify-center mb-4 ring-4 ring-secondary/50">
                <span className="text-5xl font-bold text-primary-foreground">{admin.initials}</span>
              </div>
              <h2 className="text-xl font-bold text-foreground">{admin.name}</h2>
              <Badge variant="secondary" className="mt-2 bg-secondary text-secondary-foreground">
                {admin.role}
              </Badge>
              <p className="text-sm text-muted-foreground mt-2">{admin.department}</p>
            </div>

            <div className="mt-6 space-y-4">
              <div className="flex items-center gap-3 text-sm">
                <Mail className="w-4 h-4 text-primary" />
                <span className="text-muted-foreground">{admin.email}</span>
              </div>
              <div className="flex items-center gap-3 text-sm">
                <Phone className="w-4 h-4 text-primary" />
                <span className="text-muted-foreground">{admin.phone}</span>
              </div>
              <div className="flex items-center gap-3 text-sm">
                <Calendar className="w-4 h-4 text-primary" />
                <span className="text-muted-foreground">Joined {new Date(admin.joinDate).toLocaleDateString('en-US', { month: 'long', year: 'numeric' })}</span>
              </div>
            </div>
          </CardContent>
        </Card>

        {/* Details */}
        <div className="lg:col-span-2 space-y-6">
          {/* Bio */}
          <Card className="hover:shadow-lg transition-shadow duration-300">
            <CardHeader>
              <CardTitle className="text-lg flex items-center gap-2">
                <Shield className="w-5 h-5 text-primary" />
                About
              </CardTitle>
            </CardHeader>
            <CardContent>
              <p className="text-muted-foreground leading-relaxed">{admin.bio}</p>
            </CardContent>
          </Card>

          {/* Current Site Location */}
          <Card className="hover:shadow-lg transition-transform duration-300 hover:-translate-y-1">
            <CardHeader>
              <CardTitle className="text-lg flex items-center gap-2">
                <MapPin className="w-5 h-5 text-primary" />
                Current Site Location
              </CardTitle>
            </CardHeader>
            <CardContent className="p-0 overflow-hidden">
              <div className="w-full h-[400px] bg-muted relative">
                <iframe
                  src="https://www.google.com/maps/embed?pb=!1m18!1m12!1m3!1d3769.8454508933866!2d72.83353531472913!3d19.11443498706591!2m3!1f0!2f0!3f0!3m2!1i1024!2i768!4f13.1!3m3!1m2!1s0x3be7c9d90e067383%3A0x4723f6b30f43a3d5!2sSardar%20Patel%20Institute%20of%20Technology!5e0!3m2!1sen!2sin!4v1683887483011!5m2!1sen!2sin&q=Sardar+Patel+Institute+of+Technology"
                  width="100%"
                  height="100%"
                  style={{ border: 0 }}
                  allowFullScreen={true}
                  loading="lazy"
                  referrerPolicy="no-referrer-when-downgrade"
                  title="SPIT Andheri Location"
                ></iframe>
              </div>
              <div className="p-4 bg-muted/20">
                <h4 className="font-semibold text-foreground">Sardar Patel Institute of Technology</h4>
                <p className="text-sm text-muted-foreground">Munshi Nagar, Andheri West, Mumbai, Maharashtra 400058</p>
              </div>
            </CardContent>
          </Card>
        </div>
      </div>
    </DashboardLayout>
  );
};

export default AdminProfile;
