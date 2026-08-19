import { useParams, useNavigate } from "react-router-dom";
import { useEffect, useState } from "react";
import { ArrowLeft, Phone, Mail, Calendar, Award, Shield, Clock, Briefcase, Star } from "lucide-react";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import { Progress } from "@/components/ui/progress";
import { Separator } from "@/components/ui/separator";
import DashboardLayout from "@/components/layout/DashboardLayout";
import { workersApi } from "@/lib/api";

const WorkerReport = () => {
  const { id } = useParams();
  const navigate = useNavigate();
  const [worker, setWorker] = useState<any>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const fetchWorker = async () => {
      try {
        setLoading(true);
        const response = await workersApi.getById(Number(id));
        setWorker(response.data);
      } catch (error) {
        console.error('Error fetching worker:', error);
      } finally {
        setLoading(false);
      }
    };
    if (id) fetchWorker();
  }, [id]);

  if (loading) {
    return (
      <DashboardLayout title="Worker Report" subtitle="Loading...">
        <div className="flex items-center justify-center h-64">
          <p className="text-muted-foreground">Loading worker data...</p>
        </div>
      </DashboardLayout>
    );
  }

  if (!worker) {
    return (
      <DashboardLayout title="Worker Not Found">
        <div className="flex flex-col items-center justify-center h-64">
          <p className="text-muted-foreground mb-4">Worker not found</p>
          <Button onClick={() => navigate('/workers')}>Back to Workers</Button>
        </div>
      </DashboardLayout>
    );
  }

  const getTrustScoreLabel = (score: number) => {
    if (score >= 90) return { label: 'Excellent', color: 'text-success' };
    if (score >= 80) return { label: 'Good', color: 'text-primary' };
    if (score >= 70) return { label: 'Satisfactory', color: 'text-warning' };
    return { label: 'Needs Improvement', color: 'text-destructive' };
  };

  const trustScoreInfo = getTrustScoreLabel(worker.trustScore);

  return (
    <DashboardLayout title="Worker Report" subtitle={`Viewing profile for ${worker.name}`}>
      <Button
        variant="ghost"
        className="mb-4"
        onClick={() => navigate('/workers')}
      >
        <ArrowLeft className="w-4 h-4 mr-2" />
        Back to Workers
      </Button>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Profile Card */}
        <Card className="lg:col-span-1">
          <CardContent className="pt-6">
            <div className="flex flex-col items-center text-center">
              <div className="w-24 h-24 rounded-full bg-primary flex items-center justify-center text-primary-foreground text-3xl font-bold mb-4">
                {worker.name.split(' ').map(n => n[0]).join('')}
              </div>
              <h2 className="text-xl font-bold text-foreground">{worker.name}</h2>
              <p className="text-muted-foreground">{worker.role}</p>
              <Badge className={`mt-2 ${worker.status === 'active' ? 'stock-badge-in' :
                worker.status === 'on-leave' ? 'stock-badge-low' : 'stock-badge-out'
                } border`}>
                {worker.status.charAt(0).toUpperCase() + worker.status.slice(1)}
              </Badge>

              <Separator className="my-6 w-full" />

              {/* Contact Info */}
              <div className="w-full space-y-3 text-left">
                <div className="flex items-center gap-3 p-3 rounded-lg bg-muted/50">
                  <Phone className="w-4 h-4 text-primary" />
                  <span className="text-sm">{worker.phone}</span>
                </div>
                <div className="flex items-center gap-3 p-3 rounded-lg bg-muted/50">
                  <Mail className="w-4 h-4 text-primary" />
                  <span className="text-sm truncate">{worker.email}</span>
                </div>
                <div className="flex items-center gap-3 p-3 rounded-lg bg-muted/50">
                  <Briefcase className="w-4 h-4 text-primary" />
                  <span className="text-sm">{worker.department}</span>
                </div>
                <div className="flex items-center gap-3 p-3 rounded-lg bg-muted/50">
                  <Calendar className="w-4 h-4 text-primary" />
                  <span className="text-sm">Joined {new Date(worker.joinDate).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' })}</span>
                </div>
              </div>
            </div>
          </CardContent>
        </Card>

        {/* Stats & Details */}
        <div className="lg:col-span-2 space-y-6">
          {/* Trust Score Card */}
          <Card>
            <CardHeader>
              <CardTitle className="flex items-center gap-2">
                <Star className="w-5 h-5 text-secondary" />
                Trust Score Analysis
              </CardTitle>
            </CardHeader>
            <CardContent>
              <div className="flex items-center justify-between mb-4">
                <div>
                  <div className="flex items-baseline gap-2">
                    <span className="text-5xl font-bold text-foreground">{worker.trustScore}</span>
                    <span className="text-2xl text-muted-foreground">/ 100</span>
                  </div>
                  <p className={`text-lg font-medium ${trustScoreInfo.color}`}>
                    {trustScoreInfo.label}
                  </p>
                </div>
                <div className="w-32 h-32 rounded-full border-8 border-secondary flex items-center justify-center">
                  <span className="text-3xl font-bold">{worker.trustScore}%</span>
                </div>
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-3 gap-4 mt-6">
                <div className="text-center p-4 rounded-lg bg-muted/50">
                  <Clock className="w-6 h-6 mx-auto mb-2 text-primary" />
                  <p className="text-2xl font-bold">{worker.attendance}%</p>
                  <p className="text-xs text-muted-foreground">Attendance</p>
                </div>
                <div className="text-center p-4 rounded-lg bg-muted/50">
                  <Shield className="w-6 h-6 mx-auto mb-2 text-success" />
                  <p className="text-2xl font-bold">{worker.safetyRating}%</p>
                  <p className="text-xs text-muted-foreground">Safety Rating</p>
                </div>
                <div className="text-center p-4 rounded-lg bg-muted/50">
                  <Award className="w-6 h-6 mx-auto mb-2 text-secondary" />
                  <p className="text-2xl font-bold">{worker.projectsCompleted}</p>
                  <p className="text-xs text-muted-foreground">Projects</p>
                </div>
              </div>
            </CardContent>
          </Card>

          {/* All Data Section */}
          <Card>
            <CardHeader>
              <CardTitle>All Data</CardTitle>
            </CardHeader>
            <CardContent>
              <div className="grid grid-cols-2 gap-4">
                <div className="p-4 rounded-lg border">
                  <p className="text-sm text-muted-foreground mb-1">Worker ID</p>
                  <p className="font-mono font-medium">{worker.id}</p>
                </div>
                <div className="p-4 rounded-lg border">
                  <p className="text-sm text-muted-foreground mb-1">Current Project</p>
                  <p className="font-medium">{worker.currentProject}</p>
                </div>
                <div className="p-4 rounded-lg border">
                  <p className="text-sm text-muted-foreground mb-1">Department</p>
                  <p className="font-medium">{worker.department}</p>
                </div>
                <div className="p-4 rounded-lg border">
                  <p className="text-sm text-muted-foreground mb-1">Role</p>
                  <p className="font-medium">{worker.role}</p>
                </div>
              </div>

              <Separator className="my-6" />






            </CardContent>
          </Card>
        </div>
      </div>
    </DashboardLayout>
  );
};

export default WorkerReport;
