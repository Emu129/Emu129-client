class dofus.graphics.gapi.ui.gameresult.GameResultPlayerLightPVP extends ank.gapi.core.UIBasicComponent
{
   var _lblCurrentHonour;
   var _lblKama;
   var _lblRank;
   var _lblWinHonour;
   var _ldrAllDrop;
   var _mcAlignment;
   var _pbXP;
   var _mcList;
   var _oItems;
   var addToQueue;
   var api;
   static var MAX_DROPS_DISPLAYED = 5;
   function GameResultPlayerLightPVP()
   {
      super();
   }
   function set list(mcList)
   {
      this._mcList = mcList;
   }
   function setValue(bUsed, sSuggested, oItem)
   {
      var _loc5_ = dofus.graphics.gapi.ui.gameresult.GameResultRow;
      this._oItems = oItem;
      if(!bUsed)
      {
         return;
      }
      var _loc6_ = oItem.rank > 0;
      var _loc7_ = !_global.isNaN(oItem.winhonour) ? oItem.winhonour : 0;
      this._pbXP._visible = this._lblRank._visible = this._lblWinHonour._visible = _loc6_;
      this._lblCurrentHonour._visible = this._mcAlignment._visible = _loc6_;
      if(_loc6_)
      {
         this._pbXP.enabled = true;
         _loc5_.showGain(this._pbXP,oItem.minhonour,oItem.maxhonour,oItem.honour,_loc7_);
         this._lblCurrentHonour.text = String(oItem.honour - _loc7_);
         this._lblWinHonour.text = (_loc7_ >= 0 ? " + " : " - ") + _loc5_.formatNumber(Math.abs(_loc7_),"0");
         this._lblRank.text = oItem.rank;
         this._mcAlignment.gotoAndStop(Number(oItem.alignment) + 1);
      }
      this._lblKama.text = _loc5_.formatNumber(oItem.kama,"0");
      _loc5_.showItems(this,oItem.items,MAX_DROPS_DISPLAYED);
   }
   function init()
   {
      super.init(false);
      this.api = _global.API;
      this._mcAlignment.stop();
      this.addToQueue({object:this,method:this.addListeners});
   }
   function size()
   {
      super.size();
   }
   function addListeners()
   {
      var _loc2_ = dofus.graphics.gapi.ui.gameresult.GameResultRow;
      _loc2_.listenItems(this,MAX_DROPS_DISPLAYED);
      _loc2_.listen(this,this._pbXP);
   }
   function over(oEvent)
   {
      var _loc3_ = oEvent.target;
      var _loc4_;
      switch(_loc3_)
      {
         case this._ldrAllDrop:
            _loc4_ = dofus.graphics.gapi.ui.gameresult.GameResultRow.getItemsText(this._oItems.items);
            break;
         case this._pbXP:
            _loc4_ = this.api.lang.getText("HONOUR_POINTS") + " : " + this._oItems.honour;
            _loc4_ += "\n" + this.api.lang.getText("DISGRACE_POINTS") + " : " + this._oItems.disgrace;
            break;
         default:
            dofus.graphics.gapi.ui.gameresult.GameResultRow.showItemTooltip(this._mcList,_loc3_);
            return;
      }
      this._mcList.gapi.showTooltip(_loc4_,_loc3_,-20);
   }
   function out(oEvent)
   {
      this._mcList.gapi.hideTooltip();
   }
   function click(oEvent)
   {
      dofus.graphics.gapi.ui.gameresult.GameResultRow.insertItemInChat(oEvent.target.contentData);
   }
}
