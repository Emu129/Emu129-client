// L'avancée du joueur dans la saison Temporis de son serveur (EMU129-308), telle que le serveur l'envoie. Un serveur sans
// saison n'envoie rien : il n'y a alors ni bouton ni fenêtre.
class dofus.managers.SeasonProgressManager
{
   var addEventListener;
   var removeEventListener;
   var dispatchEvent;
   var _aGauges;
   var _sEpisode;
   var _sSeason;
   var _aFinders;
   var _sFloors;
   function SeasonProgressManager()
   {
      mx.events.EventDispatcher.initialize(this);
   }
   function get isOpen()
   {
      return this._sEpisode != undefined;
   }
   function get episode()
   {
      return this._sEpisode;
   }
   // Clé du texte qui nomme la saison
   function get season()
   {
      return this._sSeason;
   }
   // {text, reached, goal}
   function get gauges()
   {
      return this._aGauges;
   }
   // Un chiffre par étage de la tour : inconnu, clé trouvée ou fini
   function get floors()
   {
      return this._sFloors;
   }
   // Celui qui a ouvert cet étage à tout le serveur ; vide s'il est encore fermé
   function getFinder(nFloor)
   {
      return this._aFinders[nFloor - 1];
   }
   // <un chiffre par étage>|<qui a ouvert le premier>|<le deuxième>|…
   function setFloors(sContent)
   {
      this._aFinders = sContent.split("|");
      this._sFloors = String(this._aFinders.shift());
      this.dispatchEvent({type:"floorsChanged"});
   }
   // <saison>~<texte>;<atteint>;<but>~…
   function read(sEpisode, sContent)
   {
      var aParts = sContent.split("~");
      this._sEpisode = sEpisode;
      this._sSeason = aParts[0];
      this._aGauges = [];
      var i = 1;
      while(i < aParts.length)
      {
         var aGauge = aParts[i].split(";");
         this._aGauges.push({text:aGauge[0],reached:Number(aGauge[1]),goal:Number(aGauge[2])});
         i = i + 1;
      }
      this.dispatchEvent({type:"progressChanged"});
   }
}
