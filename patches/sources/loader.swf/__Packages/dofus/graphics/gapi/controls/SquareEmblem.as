// Emblème de la guilde du joueur dans un carré, comme dans la fiche de caractéristiques de Dofus Retro.
class dofus.graphics.gapi.controls.SquareEmblem extends ank.gapi.core.UIBasicComponent
{
   var _ldrEmblemUp;
   var _mcBack;
   var addToQueue;
   var setMovieClipColor;
   static var CLASS_NAME = "SquareEmblem";
   function SquareEmblem()
   {
      super();
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.showEmblem});
   }
   // La taille vient de la case qui contient l'emblème
   function initScale()
   {
   }
   function getEmblem()
   {
      return _global.API.datacenter.Player.guildInfos.emblem;
   }
   function showEmblem()
   {
      this.setMovieClipColor(this._mcBack,this.getEmblem().backColor);
      this._ldrEmblemUp.addEventListener("initialization",this);
      this._ldrEmblemUp.contentPath = dofus.Constants.EMBLEMS_UP_PATH + this.getEmblem().upID + ".swf";
   }
   function initialization()
   {
      this.setMovieClipColor(this._ldrEmblemUp.content,this.getEmblem().upColor);
   }
}
