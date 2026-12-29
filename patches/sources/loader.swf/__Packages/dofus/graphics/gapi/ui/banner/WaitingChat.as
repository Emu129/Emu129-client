// Tchat du 16/9 avant l'entrée en jeu (EMU129-344) : comme dans Dofus Retro, il est là dès le choix du serveur, vide. La barre
// du bas, qui le fait vivre en jeu, n'existe pas encore. Seulement quand la page le dessine : le tchat Flash est dans la barre.
class dofus.graphics.gapi.ui.banner.WaitingChat
{
   var api;
   var _nInterval;
   var _oWebChat;
   static var _oCurrent;
   static var CHECK_DELAY = 1000;
   function WaitingChat(oAPI)
   {
      this.api = oAPI;
      this._oWebChat = new dofus.graphics.gapi.ui.banner.WebChat(this,undefined,oAPI);
      this._oWebChat.updateState();
      this._nInterval = _global.setInterval(this,"update",CHECK_DELAY);
      this.update();
   }
   // Appelé par chaque écran d'avant le jeu, dans n'importe quel ordre
   static function open(oAPI)
   {
      if(dofus.graphics.gapi.ui.banner.WebChat.isAvailable() && _oCurrent == undefined)
      {
         _oCurrent = new dofus.graphics.gapi.ui.banner.WaitingChat(oAPI);
      }
   }
   // La barre du bas prend la suite, ou le joueur revient à l'écran de connexion
   static function close()
   {
      _global.clearInterval(_oCurrent._nInterval);
      _oCurrent._oWebChat.destroy();
      _oCurrent = undefined;
   }
   function update()
   {
      dofus.graphics.gapi.ui.banner.WidescreenPanel.updateWebChat(this._oWebChat);
   }
   function changeSide()
   {
      dofus.graphics.gapi.ui.banner.WidescreenPanel.toggleSide(this.api);
      this.update();
   }
   function setWebLayout(bShown)
   {
   }
}
