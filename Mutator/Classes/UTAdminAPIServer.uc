class UTAdminAPIServer extends TcpLink;

var string Passcode;
var int APIPort;
var array<UTAdminConnection> Connections;
var Mutator OwnerMutator;

function Initialize(string InPasscode, int InPort, Mutator InMutator)
{
    Passcode = InPasscode;
    APIPort = InPort;
    OwnerMutator = InMutator;
    
    LinkMode = MODE_Line;
    ReceiveMode = RMODE_Event;
    
    if (BindPort(APIPort, true) > 0)
    {
        Listen();
        Log("UTAdminAPIServer: Listening on port" @ APIPort);
    }
    else
    {
        Log("UTAdminAPIServer: ERROR - Failed to bind to port" @ APIPort);
    }
}

event GainedChild(Actor C)
{
    local UTAdminConnection NewConnection;
    
    Super.GainedChild(C);
    
    NewConnection = UTAdminConnection(C);
    if (NewConnection != None)
    {
        Connections[Connections.Length] = NewConnection;
        NewConnection.LinkMode = MODE_Line;
        NewConnection.ReceiveMode = RMODE_Event;
        NewConnection.SetPasscode(Passcode);
        NewConnection.SetOwnerMutator(OwnerMutator);
        Log("UTAdminAPIServer: New connection accepted, total connections:" @ Connections.Length);
    }
}

event LostChild(Actor C)
{
    local int i;
    
    Super.LostChild(C);
    
    for (i = 0; i < Connections.Length; i++)
    {
        if (Connections[i] == C)
        {
            Connections.Remove(i, 1);
            Log("UTAdminAPIServer: Connection closed, remaining connections:" @ Connections.Length);
            break;
        }
    }
}

defaultproperties
{
    AcceptClass=class'UTAdminConnection'
}
