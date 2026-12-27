// Bouton cadeau posé sur la carte tant qu'une récompense de succès attend (EMU129-62). On le déplace par sa poignée.
class dofus.graphics.gapi.ui.AchievementRewards extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _btnAchievementRewards;
   var _btnClose;
   var _nGrabX;
   var _nGrabY;
   var _srDrag;
   var _visible;
   var _x;
   var _y;
   var addToQueue;
   var api;
   var gapi;
   var getBounds;
   var onMouseMove;
   var unloadThis;
   // Gardée d'une ouverture à l'autre
   static var _oPosition;
   static var CLASS_NAME = "AchievementRewards";
   // Près d'un bord, le bouton s'y colle
   static var SNAP_DISTANCE = 20;
   function AchievementRewards()
   {
      super();
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function createChildren()
   {
      if(_oPosition != undefined)
      {
         this._x = _oPosition.x;
         this._y = _oPosition.y;
      }
      this.followGame();
      this.addToQueue({object:this,method:this.addListeners});
   }
   function addListeners()
   {
      this._btnClose.addEventListener("click",this);
      this._btnAchievementRewards.addEventListener("click",this);
      this._btnAchievementRewards.addEventListener("over",this);
      this._btnAchievementRewards.addEventListener("out",this);
      var ref = this;
      this._srDrag.onPress = function()
      {
         ref._nGrabX = _root._xmouse - ref._x;
         ref._nGrabY = _root._ymouse - ref._y;
         ref.onMouseMove = ref.followMouse;
      };
      this._srDrag.onRelease = this._srDrag.onReleaseOutside = function()
      {
         delete ref.onMouseMove;
      };
   }
   function destroy()
   {
      this.gapi.hideTooltip();
      this.api.datacenter.Game.removeEventListener("stateChanged",this);
      _oPosition = {x:this._x,y:this._y};
   }
   // Chaque combat, puis chaque retour sur la carte, part d'un nouvel objet Game
   function followGame()
   {
      this.api.datacenter.Game.addEventListener("stateChanged",this);
      this.stateChanged();
   }
   // Caché pendant un combat, où aucune récompense ne se prend
   function stateChanged()
   {
      this._visible = !this.api.datacenter.Game.isFight;
   }
   function followMouse()
   {
      var oBounds = this.getBounds();
      this._x = this.snap(_root._xmouse - this._nGrabX,oBounds.xMin,oBounds.xMax,this.gapi.screenWidth);
      this._y = this.snap(_root._ymouse - this._nGrabY,oBounds.yMin,oBounds.yMax,this.gapi.screenHeight);
   }
   function snap(nPosition, nMin, nMax, nLimit)
   {
      if(nPosition + nMin < SNAP_DISTANCE)
      {
         return - nMin;
      }
      return nLimit - nPosition - nMax < SNAP_DISTANCE ? nLimit - nMax : nPosition;
   }
   function click(oEvent)
   {
      if(oEvent.target == this._btnClose)
      {
         this.unloadThis();
         return undefined;
      }
      this.api.sounds.events.onBannerRoundButtonClick();
      this.gapi.loadUIComponent("AchievementRewardsViewer","AchievementRewardsViewer",undefined,{bStayIfPresent:true});
   }
   function over(oEvent)
   {
      this.gapi.showTooltip(this.api.lang.getText("UNCLAIMED_REWARDS"),oEvent.target,-20);
   }
   function out()
   {
      this.gapi.hideTooltip();
   }
}
