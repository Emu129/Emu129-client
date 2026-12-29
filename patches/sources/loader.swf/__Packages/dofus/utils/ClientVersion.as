// Version affichée au joueur (EMU129-313) : au démarrage, sur l'écran de connexion, avec /version et au clic droit.
// apply.pl remplace les @...@ à la compilation.
class dofus.utils.ClientVersion
{
   // « 1.2.0 », ou « dev » pour un client qui n'est pas publié.
   static function getNumber()
   {
      var sVersion = "@CLIENT_VERSION@";
      return sVersion.charAt(0) == "v" ? sVersion.substr(1) : sVersion;
   }
   // Envoyée au serveur, qui refuse un client trop ancien : « Alaxar 1.2.0 » (ClientVersionPolicy).
   static function getHandshake()
   {
      return "Alaxar " + dofus.utils.ClientVersion.getNumber();
   }
   static function getGameText(bHtml)
   {
      return "Alaxar " + dofus.utils.ClientVersion.toBold("@CLIENT_VERSION@",bHtml) + " (build @CLIENT_BUILD@) - base Dofus " + dofus.Constants.VERSION + "." + dofus.Constants.SUBVERSION + "." + dofus.Constants.SUBSUBVERSION;
   }
   // Ruffle se fait passer pour un Flash Player de révision 0, toujours sous Linux ; ceux d'Adobe ont une vraie révision.
   static function getPlayerText(bHtml)
   {
      var aVersion = System.capabilities.version.split(" ");
      var aNumbers = aVersion[1].split(",");
      var bIsRuffle = aNumbers[1] == "0" && (aNumbers[2] == "0" && aNumbers[3] == "0");
      var sPlayer = !bIsRuffle ? "Flash Player " + dofus.utils.ClientVersion.toBold(aNumbers[0],bHtml) : "Ruffle " + dofus.utils.ClientVersion.toBold("@RUFFLE_VERSION@",bHtml) + " (build @RUFFLE_BUILD@)";
      var sPlatform = dofus.utils.ClientVersion.getPlatform(!bIsRuffle ? aVersion[0] : undefined);
      return sPlatform == undefined ? sPlayer : sPlayer + " | " + dofus.utils.ClientVersion.toBold(sPlatform,bHtml);
   }
   // Pour Ruffle installé, c'est l'Uplauncher qui dit le système, avec la variable platform.
   static function getPlatform(sSystem)
   {
      if(System.capabilities.playerType != "StandAlone")
      {
         return "Navigateur";
      }
      switch(sSystem != undefined ? sSystem : _root.platform)
      {
         case "WIN":
         case "windows":
            return "Windows";
         case "MAC":
         case "macos":
            return "Mac";
         case "LNX":
         case "linux":
            return "Linux";
         default:
            return undefined;
      }
   }
   static function toBold(sText, bHtml)
   {
      return !bHtml ? sText : "<b>" + sText + "</b>";
   }
}
