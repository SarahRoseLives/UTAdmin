class UTAdminMessage extends LocalMessage;

static function string GetString(
    optional int Switch,
    optional PlayerReplicationInfo RelatedPRI_1, 
    optional PlayerReplicationInfo RelatedPRI_2,
    optional Object OptionalObject
    )
{
    return string(OptionalObject);
}

static function Color GetColor(
    optional int Switch,
    optional PlayerReplicationInfo RelatedPRI_1, 
    optional PlayerReplicationInfo RelatedPRI_2
    )
{
    return Default.DrawColor;
}

defaultproperties
{
    bIsUnique=False
    bIsPartiallyUnique=False
    bIsConsoleMessage=True
    bFadeMessage=True
    DrawColor=(R=0,G=255,B=0,A=255)
    Lifetime=6
    bBeep=False
}
