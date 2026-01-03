class UTAdmin extends Mutator config(UTAdmin);

var() config string AdminPasscode;
var() config int AdminAPIPort;
var UTAdminAPIServer APIServer;

static function FillPlayInfo(PlayInfo PlayInfo)
{
    Super.FillPlayInfo(PlayInfo);
    
    PlayInfo.AddSetting("UTAdmin", "AdminPasscode", "API Passcode", 0, 1, "Text", "64");
    PlayInfo.AddSetting("UTAdmin", "AdminAPIPort", "API Port", 0, 2, "Text", "5;1024:65535");
}

static event string GetDescriptionText(string PropName)
{
    switch (PropName)
    {
        case "AdminPasscode":
            return "Password required to access the admin API. CHANGE THIS from the default!";
        case "AdminAPIPort":
            return "TCP port number for the admin API server (default: 7778)";
    }
    return Super.GetDescriptionText(PropName);
}

function PostBeginPlay()
{
    Super.PostBeginPlay();
    
    Log("UTAdmin: Initializing...");
    
    if (AdminPasscode == "" || AdminPasscode == "changeme")
    {
        Log("UTAdmin: WARNING - AdminPasscode not configured or using default value! Set AdminPasscode in UTAdmin.ini");
    }
    
    if (AdminAPIPort <= 0)
    {
        AdminAPIPort = 7778;
        SaveConfig();
        Log("UTAdmin: Using default port 7778");
    }
    
    APIServer = Spawn(class'UTAdminAPIServer');
    if (APIServer != None)
    {
        APIServer.Initialize(AdminPasscode, AdminAPIPort, self);
        Log("UTAdmin: API Server started on port" @ AdminAPIPort);
    }
    else
    {
        Log("UTAdmin: ERROR - Failed to spawn API Server!");
    }
}

function Destroyed()
{
    if (APIServer != None)
    {
        APIServer.Destroy();
    }
    Super.Destroyed();
}

defaultproperties
{
    FriendlyName="UT Admin API"
    Description="Exposes a clean REST-like API for external admin tools"
    GroupName="UTAdmin"
    AdminPasscode="changeme"
    AdminAPIPort=7778
    bAddToServerPackages=True
}
