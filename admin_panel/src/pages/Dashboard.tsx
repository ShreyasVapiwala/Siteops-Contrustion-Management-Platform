import { useState, useEffect } from "react";
import { useNavigate } from "react-router-dom";
import { ChevronRight, MapPin, Clock, Users, TrendingUp, AlertTriangle, CheckCircle, Calendar, Package, Search, Filter, FileDown, ShieldCheck } from "lucide-react";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import { Progress } from "@/components/ui/progress";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import DashboardLayout from "@/components/layout/DashboardLayout";
import { workersApi, coordinatorsApi, materialsApi, sitesApi } from "@/lib/api";
import constructionSite from "@/assets/construction-site.jpg";


const Dashboard = () => {
  const navigate = useNavigate();
  const [geoFence, setGeoFence] = useState(5);
  const [workers, setWorkers] = useState<any[]>([]);
  const [coordinators, setCoordinators] = useState<any[]>([]);
  const [materials, setMaterials] = useState<any[]>([]);
  const [sites, setSites] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const fetchData = async () => {
      try {
        setLoading(true);
        const [workersRes, coordinatorsRes, materialsRes, sitesRes] = await Promise.all([
          workersApi.getAll(),
          coordinatorsApi.getAll(),
          materialsApi.getAll(),
          sitesApi.getAll(),
        ]);
        setWorkers(workersRes.data);
        setCoordinators(coordinatorsRes.data);
        setMaterials(materialsRes.data);
        setSites(sitesRes.data);
      } catch (error) {
        console.error('Error fetching dashboard data:', error);
      } finally {
        setLoading(false);
      }
    };
    fetchData();
  }, []);

  const handleGeoFenceChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    setGeoFence(Number(e.target.value));
    // In a real app, this would debounce and send to backend
    console.log("Geofence updated to:", e.target.value);
  };

  const activeWorkers = workers.filter(w => w.status === 'active').length || 0;
  const activeCoordinators = coordinators.filter(c => c.status === 'active').length || 0;
  const lowStockCount = materials.filter(m => m.stockStatus === "Low Stock" || m.stockStatus === "Out of Stock").length;
  const pendingDeliveries = 3; // This would come from an actual deliveries endpoint

  if (loading) {
    return (
      <DashboardLayout title="Manager Dashboard" subtitle="Loading...">
        <div className="flex items-center justify-center h-64">
          <p className="text-muted-foreground">Loading dashboard data...</p>
        </div>
      </DashboardLayout>
    );
  }

  const getStatusColor = (status: string) => {
    switch (status) {
      case 'success': return 'bg-success/10 text-success border-success/20';
      case 'scheduled': return 'bg-primary/10 text-primary border-primary/20';
      case 'urgent': return 'bg-destructive/10 text-destructive border-destructive/20';
      case 'info': return 'bg-info/10 text-info border-info/20';
      default: return 'bg-muted text-muted-foreground';
    }
  };

  const getStatusIcon = (status: string) => {
    switch (status) {
      case 'success': return <CheckCircle className="w-5 h-5 text-success" />;
      case 'scheduled': return <Calendar className="w-5 h-5 text-primary" />;
      case 'urgent': return <AlertTriangle className="w-5 h-5 text-destructive" />;
      case 'info': return <Users className="w-5 h-5 text-info" />;
      default: return null;
    }
  };

  return (
    <DashboardLayout
      title="Manager Dashboard"
      subtitle={sites.length > 0 ? `Monitoring project "${sites[0].sname}"` : "Loading project data..."}
    >
      {/* Quick Stats Row */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-4 mb-6">
        <Card
          className="stat-card-yellow cursor-pointer hover:shadow-lg transition-shadow border"
          onClick={() => navigate('/workers')}
        >
          <CardContent className="flex items-center justify-between p-4">
            <div className="flex items-center gap-4">
              <div className="w-12 h-12 rounded-xl bg-secondary flex items-center justify-center">
                <Users className="w-6 h-6 text-secondary-foreground" />
              </div>
              <div>
                <h3 className="font-semibold text-foreground">Your Workers</h3>
                <p className="text-sm text-muted-foreground">{activeWorkers} active on site</p>
              </div>
            </div>
            <ChevronRight className="w-5 h-5 text-muted-foreground" />
          </CardContent>
        </Card>

        <Card
          className="stat-card-yellow cursor-pointer hover:shadow-lg transition-shadow border"
          onClick={() => navigate('/coordinators')}
        >
          <CardContent className="flex items-center justify-between p-4">
            <div className="flex items-center gap-4">
              <div className="w-12 h-12 rounded-xl bg-secondary flex items-center justify-center">
                <Users className="w-6 h-6 text-secondary-foreground" />
              </div>
              <div>
                <h3 className="font-semibold text-foreground">Your Coordinators</h3>
                <p className="text-sm text-muted-foreground">{activeCoordinators} supervisors online</p>
              </div>
            </div>
            <ChevronRight className="w-5 h-5 text-muted-foreground" />
          </CardContent>
        </Card>

        <Card
          className="stat-card-yellow cursor-pointer hover:shadow-lg transition-shadow border"
          onClick={() => navigate('/materials')}
        >
          <CardContent className="flex items-center justify-between p-4">
            <div className="flex items-center gap-4">
              <div className="w-12 h-12 rounded-xl bg-muted flex items-center justify-center">
                <Package className="w-6 h-6 text-foreground" />
              </div>
              <div>
                <h3 className="font-semibold text-foreground">Material Data</h3>
                <p className="text-sm text-muted-foreground">{pendingDeliveries} deliveries pending</p>
              </div>
            </div>
            <ChevronRight className="w-5 h-5 text-muted-foreground" />
          </CardContent>
        </Card>
      </div>

      {/* Main Content Grid */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {/* Site Overview */}
        <Card className="overflow-hidden">
          <CardHeader className="flex flex-row items-center justify-between pb-2">
            <div className="flex items-center gap-2">
              <MapPin className="w-5 h-5 text-primary" />
              <CardTitle className="text-lg">Site Overview</CardTitle>
            </div>
            <Badge variant="secondary" className="bg-success/20 text-success border-0">
              ACTIVE PHASE
            </Badge>
          </CardHeader>
          <CardContent className="p-0">
            <div className="relative h-64">
              <img
                src={constructionSite}
                alt="Construction Site"
                className="w-full h-full object-cover"
              />
              <div className="absolute inset-0 bg-gradient-to-t from-foreground/80 to-transparent"></div>
              <div className="absolute bottom-4 left-4 text-primary-foreground">
                <p className="text-xs uppercase tracking-wider opacity-80">Current Focus</p>
                <h3 className="text-xl font-bold">{sites.length > 0 ? sites[0].sname : 'Construction Site'}</h3>
                <p className="text-sm opacity-80">Primary Location</p>
              </div>

            </div>

            <div className="p-4 grid grid-cols-1 sm:grid-cols-2 gap-4">
              <div className="bg-card rounded-lg p-4 border">
                <p className="text-xs text-muted-foreground uppercase mb-1">Overall Completion</p>
                <div className="flex items-end gap-2">
                  <span className="text-3xl font-bold text-foreground">{sites.length > 0 ? sites[0].progress : 0}%</span>
                  <span className="text-sm text-success mb-1 flex items-center gap-1">
                    <TrendingUp className="w-3 h-3" />
                    +5%
                  </span>
                </div>
                <Progress value={sites.length > 0 ? sites[0].progress : 0} className="h-2 mt-2" />
              </div>
              <div className="bg-card rounded-lg p-4 border">
                <p className="text-xs text-muted-foreground uppercase mb-1">Time to Deadline</p>
                <div className="flex items-end gap-2">
                  <span className="text-3xl font-bold text-foreground">8</span>
                  <span className="text-lg text-foreground mb-1">Weeks</span>
                </div>
                <div className="flex items-center gap-1 text-sm text-muted-foreground mt-2">
                  <Clock className="w-3 h-3" />
                  Est: March 2026
                </div>
              </div>
            </div>

            {/* Geofencing Input */}
            <div className="px-4 pb-4">
              <div className="bg-card rounded-lg p-4 border space-y-3">
                <div className="flex items-center gap-3 mb-2">
                  <div className="p-2 bg-primary/10 rounded-lg">
                    <ShieldCheck className="w-5 h-5 text-primary" />
                  </div>
                  <div>
                    <Label htmlFor="geofence" className="text-sm font-medium">Geofencing Border</Label>
                    <p className="text-xs text-muted-foreground">Set virtual perimeter radius (meters)</p>
                  </div>
                </div>

                <div className="flex flex-col gap-2">
                  <Input
                    id="geofence"
                    type="text"
                    value={geoFence}
                    onChange={(e) => setGeoFence(Number(e.target.value) || 0)}
                    className="font-mono"
                    placeholder="Enter radius..."
                  />
                  <Button size="sm" className="w-full">
                    Update Perimeter
                  </Button>
                </div>
              </div>
            </div>
          </CardContent>
        </Card>

        {/* Project Daily Feed */}
        <Card>
          <CardHeader className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4 sm:gap-0">
            <div>
              <CardTitle className="text-lg">Project Daily Feed</CardTitle>
              <p className="text-sm text-muted-foreground">Latest updates from the construction floor</p>
            </div>
            <div className="flex gap-2 w-full sm:w-auto">
              <Button variant="default" size="sm" className="flex-1 sm:flex-none">
                <FileDown className="w-4 h-4 mr-2" />
                Export
              </Button>
              <Button variant="outline" size="sm">
                <Filter className="w-4 h-4" />
              </Button>
            </div>
          </CardHeader>
          <CardContent>
            <div className="space-y-4 max-h-[500px] overflow-y-auto pr-2 custom-scrollbar">
              {[
                {
                  id: 1,
                  title: "Foundation Poured",
                  status: "success",
                  description: "Block B groundwork completed ahead of schedule by Team Alpha.",
                  time: "09:42 AM",
                  assignee: "Rohan Sharma"
                },
                {
                  id: 2,
                  title: "Concrete Delivery",
                  status: "scheduled",
                  description: "3 units of Grade-40 concrete arriving at Gate 2 tomorrow.",
                  time: "Tomorrow, 08:00 AM",
                  assignee: "LogiTruck Inc."
                },
                {
                  id: 3,
                  title: "Safety Audit Required",
                  status: "urgent",
                  description: "Scaffolding inspection overdue for West Wing Zone C facade.",
                  time: "Overdue by 2h",
                  assignee: "HighField Safety"
                },
                {
                  id: 4,
                  title: "Blueprint Update",
                  status: "info",
                  description: "Revised electrical layout for 2nd floor approved by architect.",
                  time: "11:30 AM",
                  assignee: "Design Studio"
                },
                {
                  id: 5,
                  title: "Equipment Maintenance",
                  status: "scheduled",
                  description: "Crane #4 scheduled for routine hydraulic maintenance.",
                  time: "Fri, 2:00 PM",
                  assignee: "TechServ"
                },
                {
                  id: 6,
                  title: "Worker Orientation",
                  status: "info",
                  description: "New batch of 15 workers completed safety induction.",
                  time: "Yesterday, 4:00 PM",
                  assignee: "HR Dept"
                }
              ].map((item: any) => (
                <div
                  key={item.id}
                  className="p-4 rounded-lg bg-card border hover:shadow-md transition-shadow cursor-pointer card-hover"
                >
                  <div className="flex items-start gap-4">
                    <div className="mt-1 p-2 rounded-full bg-muted/50">
                      {getStatusIcon(item.status)}
                    </div>
                    <div className="flex-1">
                      <div className="flex items-center justify-between mb-1">
                        <h4 className="font-semibold text-foreground">{item.title}</h4>
                        <Badge variant="outline" className={`text-xs font-semibold px-2 py-0.5 border-0 ${getStatusColor(item.status)}`}>
                          {item.status.toUpperCase()}
                        </Badge>
                      </div>
                      <p className="text-sm text-muted-foreground mb-3">{item.description}</p>
                      <div className="flex items-center gap-4 text-xs text-muted-foreground font-medium">
                        <span className="flex items-center gap-1.5 bg-muted/30 px-2 py-1 rounded">
                          <Clock className="w-3.5 h-3.5" />
                          {item.time}
                        </span>
                        <span className="flex items-center gap-1.5 bg-muted/30 px-2 py-1 rounded">
                          <Users className="w-3.5 h-3.5" />
                          {item.assignee}
                        </span>
                      </div>
                    </div>
                  </div>
                </div>
              ))}
            </div>

            <div className="pt-4 flex items-center justify-end border-t mt-4">
              <Button variant="link" className="text-primary hover:text-primary/80 transition-colors">
                View 24h Detailed Log →
              </Button>
            </div>
          </CardContent>
        </Card>
      </div>
    </DashboardLayout >
  );
};

export default Dashboard;
