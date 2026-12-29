// Paquets des saisons Temporis, au format de Dofus Retro : « YT », le numéro de la saison, « | », puis le message.
// Un serveur sans saison n'en envoie aucun.
class dofus.aks.Season extends dofus.aks.Handler
{
   var api;
   var aks;
   static var PARCHOMANCY = "2";
   // L'avancée, pour toutes les saisons
   static var PROGRESS = "spg";
   function Season(oAKS, oAPI)
   {
      super.initialize(oAKS,oAPI);
   }
   function onPacket(sContent)
   {
      var nSeparator = sContent.indexOf("|");
      var sEpisode = sContent.substr(0,nSeparator);
      var sMessage = sContent.substr(nSeparator + 1);
      if(sMessage.substr(0,3) == PROGRESS)
      {
         this.api.datacenter.Player.SeasonProgress.read(sEpisode,sMessage.substr(3));
         this.api.ui.getUIComponent("Banner").showSeasonButtons();
      }
      else if(sEpisode == PARCHOMANCY)
      {
         this.onParchomancy(sMessage);
      }
   }
   function onParchomancy(sMessage)
   {
      var sContent = sMessage.substr(3);
      switch(sMessage.substr(0,3))
      {
         case "sqc":
            this.onDecks(sContent);
            break;
         case "twr":
            this.api.datacenter.Player.SeasonProgress.setFloors(sContent);
            break;
         case "sqe":
            this.onRenamed(sContent.charAt(0) == "K",sContent.substr(1));
            break;
         default:
            // sqm et sqr : la barre de sorts, que le serveur envoie aussi, dit déjà la même chose
            return;
      }
   }
   // <deck choisi>~<numéro>|<nom>|<sorts>~…
   function onDecks(sContent)
   {
      var aDecks = sContent.split("~");
      var aNames = [];
      var i = 1;
      while(i < aDecks.length)
      {
         var aDeck = aDecks[i].split("|");
         aNames[Number(aDeck[0])] = aDeck[1];
         i = i + 1;
      }
      this.api.datacenter.Player.SpellDecks.setDecks(Number(aDecks[0]),aNames);
      this.api.ui.getUIComponent("Banner").showSeasonButtons();
   }
   function onRenamed(bAccepted, sContent)
   {
      var aDeck = sContent.split("|");
      this.api.datacenter.Player.SpellDecks.rename(Number(aDeck[0]),aDeck[1]);
      if(!bAccepted)
      {
         this.api.kernel.showMessage(undefined,this.api.lang.getText("TR2_DECK_NAME_REFUSED"),"ERROR_CHAT");
      }
   }
   function askProgress()
   {
      this.aks.send("YT" + this.api.datacenter.Player.SeasonProgress.episode + "|" + PROGRESS,false);
   }
   function askTower()
   {
      this.sendParchomancy("twr");
   }
   function loadDeck(nDeckID)
   {
      this.sendParchomancy("sql" + nDeckID);
   }
   function moveSpell(nSpellID, nCell)
   {
      this.sendParchomancy("sqm" + this.api.datacenter.Player.SpellDecks.current + "|" + nSpellID + "|" + nCell);
   }
   function removeSpell(nCell)
   {
      this.sendParchomancy("sqr" + this.api.datacenter.Player.SpellDecks.current + "|" + nCell);
   }
   function renameDeck(nDeckID, sName)
   {
      this.sendParchomancy("sqe" + nDeckID + "|" + sName);
   }
   function sendParchomancy(sMessage)
   {
      this.aks.send("YT" + PARCHOMANCY + "|" + sMessage,false);
   }
}
