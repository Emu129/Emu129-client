class dofus.graphics.gapi.ui.Timeline extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   // Ordre de jeu de Dofus Retro (EMU129-137) : numéro du tour de table, et boutons pour le monter en haut de l'écran
   var _btnDown;
   var _btnUp;
   var _mcTableTurnDown;
   var _mcTableTurnUp;
   var _tl;
   var _txtTableTurnDown;
   var _txtTableTurnUp;
   var addToQueue;
   var api;
   var gapi;
   static var CLASS_NAME = "Timeline";
   static var UP_OFFSET = 350;
   static var FIGHT_BUTTONS_OFFSET = 40;
   static var PARTY_OFFSET = 39;
   // Gardé d'un combat à l'autre, jusqu'à la fermeture du client
   static var _bUp = false;
   function Timeline()
   {
      super();
   }
   static function get isUp()
   {
      return dofus.graphics.gapi.ui.Timeline._bUp;
   }
   function update()
   {
      this._tl.update();
   }
   function nextTurn(id, bWithoutTween)
   {
      this.showTableTurn();
      this._tl.nextTurn(id,bWithoutTween);
   }
   function get timelineControl()
   {
      return this._tl;
   }
   function hideItem(id)
   {
      this._tl.hideItem(id);
   }
   function showItem(id)
   {
      this._tl.showItem(id);
   }
   function itemOver(id)
   {
      this._tl.itemOver(id);
   }
   function itemOut(id)
   {
      this._tl.itemOut(id);
   }
   function startChrono(nDuration)
   {
      this._tl.startChrono(nDuration);
   }
   function stopChrono()
   {
      this._tl.stopChrono();
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.addListeners});
      if(dofus.graphics.gapi.ui.Timeline._bUp)
      {
         this.moveContent(- UP_OFFSET);
         this.setNeighboursUp(true);
      }
      this.showButtons();
      this.showTableTurn();
   }
   function addListeners()
   {
      var ref = this;
      this._btnUp.addEventListener("click",this);
      this._btnDown.addEventListener("click",this);
      this._mcTableTurnUp.onRollOver = this._mcTableTurnDown.onRollOver = function()
      {
         ref.showTableTurnTooltip();
      };
      this._mcTableTurnUp.onRollOut = this._mcTableTurnDown.onRollOut = function()
      {
         ref.gapi.hideTooltip();
      };
   }
   function destroy()
   {
      if(dofus.graphics.gapi.ui.Timeline._bUp)
      {
         this.setNeighboursUp(false);
      }
      this.gapi.hideTooltip();
   }
   function click(oEvent)
   {
      this.setUp(oEvent.target == this._btnUp);
   }
   function setUp(bUp)
   {
      if(dofus.graphics.gapi.ui.Timeline._bUp == bUp)
      {
         return undefined;
      }
      dofus.graphics.gapi.ui.Timeline._bUp = bUp;
      this.moveContent(!bUp ? UP_OFFSET : - UP_OFFSET);
      this.setNeighboursUp(bUp);
      this.showButtons();
   }
   function setNeighboursUp(bUp)
   {
      // Les boutons de combat et le groupe laissent la place à l'ordre de jeu, ou la reprennent
      this.api.ui.getUIComponent("FightOptionButtons").setMovedDown(bUp);
      this.api.ui.getUIComponent("Party").setMovedDown(bUp);
   }
   function moveContent(nOffset)
   {
      var _loc3_ = [this._tl,this._btnUp,this._btnDown,this._txtTableTurnUp,this._txtTableTurnDown,this._mcTableTurnUp,this._mcTableTurnDown];
      var _loc4_ = 0;
      while(_loc4_ < _loc3_.length)
      {
         _loc3_[_loc4_]._y += nOffset;
         _loc4_ = _loc4_ + 1;
      }
   }
   function showButtons()
   {
      var _loc2_ = dofus.graphics.gapi.ui.Timeline._bUp;
      this._btnUp._visible = !_loc2_;
      this._txtTableTurnDown._visible = !_loc2_;
      this._mcTableTurnDown._visible = !_loc2_;
      this._btnDown._visible = _loc2_;
      this._txtTableTurnUp._visible = _loc2_;
      this._mcTableTurnUp._visible = _loc2_;
   }
   function getTableTurn()
   {
      var _loc2_ = this.api.datacenter.Game.currentTableTurn;
      return !_global.isNaN(_loc2_) ? String(_loc2_) : "";
   }
   function showTableTurn()
   {
      this._txtTableTurnUp.text = this.getTableTurn();
      this._txtTableTurnDown.text = this.getTableTurn();
   }
   function showTableTurnTooltip()
   {
      if(this.gapi.isCursorHidden())
      {
         this.gapi.showTooltip(this.api.lang.getText("TURNS_NUMBER") + " : " + this.getTableTurn(),_root._xmouse,_root._ymouse - 20);
      }
   }
}
