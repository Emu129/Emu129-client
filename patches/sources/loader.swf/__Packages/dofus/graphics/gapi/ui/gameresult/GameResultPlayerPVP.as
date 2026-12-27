class dofus.graphics.gapi.ui.gameresult.GameResultPlayerPVP extends ank.gapi.core.UIBasicComponent
{
   var _lblKama;
   var _lblLevel;
   var _lblName;
   var _lblRank;
   var _lblWinDisgrace;
   var _lblWinHonour;
   var _ldrAllDrop;
   var _ldrGuild;
   var _mcAlignment;
   var _mcDeadHead;
   var _pbDisgrace;
   var _pbHonour;
   var _mcList;
   var _oItems;
   var addToQueue;
   var api;
   static var MAX_DROPS_DISPLAYED = 6;
   function GameResultPlayerPVP()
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
         if(this._lblName.text != undefined)
         {
            this.clear();
         }
         return;
      }
      var _loc6_ = oItem.rank > 0;
      this._lblName.text = oItem.name;
      this._lblLevel.text = oItem.level;
      this.showHonour(_loc6_);
      if(_loc6_)
      {
         this._pbHonour.enabled = this._pbDisgrace.enabled = true;
         _loc5_.showGain(this._pbHonour,oItem.minhonour,oItem.maxhonour,oItem.honour,oItem.winhonour);
         _loc5_.showGain(this._pbDisgrace,oItem.mindisgrace,oItem.maxdisgrace,oItem.disgrace,oItem.windisgrace);
         this._mcAlignment.gotoAndStop(Number(oItem.alignment) + 1);
      }
      this._lblWinHonour.text = _loc5_.formatNumber(oItem.winhonour,"");
      this._lblWinDisgrace.text = _loc5_.formatNumber(oItem.windisgrace,"");
      this._lblRank.text = _loc5_.formatNumber(oItem.rank,"");
      this._lblKama.text = _loc5_.formatNumber(oItem.kama,"");
      this._ldrGuild.contentPath = !oItem.bDead ? dofus.Constants.GUILDS_MINI_PATH + oItem.gfx + ".swf" : "";
      this._mcDeadHead._visible = oItem.bDead;
      _loc5_.showItems(this,oItem.items,MAX_DROPS_DISPLAYED);
   }
   function showHonour(bVisible)
   {
      this._pbHonour._visible = this._pbDisgrace._visible = bVisible;
      this._lblWinHonour._visible = this._lblWinDisgrace._visible = bVisible;
      this._lblRank._visible = this._mcAlignment._visible = bVisible;
   }
   function clear()
   {
      this.showHonour(false);
      this._lblName.text = this._lblLevel.text = this._lblKama.text = "";
      this._ldrGuild.contentPath = "";
      this._mcDeadHead._visible = false;
      dofus.graphics.gapi.ui.gameresult.GameResultRow.showItems(this,new Array(),MAX_DROPS_DISPLAYED);
   }
   function init()
   {
      super.init(false);
      this.api = _global.API;
      this._mcAlignment.stop();
      this._mcDeadHead._visible = this._pbHonour._visible = this._pbDisgrace._visible = this._mcAlignment._visible = false;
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
      _loc2_.listen(this,this._pbHonour);
      _loc2_.listen(this,this._pbDisgrace);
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
         case this._pbHonour:
            _loc4_ = this._oItems.honour + " / " + this._oItems.maxhonour;
            break;
         case this._pbDisgrace:
            _loc4_ = this._oItems.disgrace + " / " + this._oItems.maxdisgrace;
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
