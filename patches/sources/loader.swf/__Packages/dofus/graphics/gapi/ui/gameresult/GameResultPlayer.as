class dofus.graphics.gapi.ui.gameresult.GameResultPlayer extends ank.gapi.core.UIBasicComponent
{
   var _lblGuildXP;
   var _lblKama;
   var _lblLevel;
   var _lblMountXP;
   var _lblName;
   var _lblWinXP;
   var _ldrAllDrop;
   var _ldrGuild;
   var _ldrLockXp;
   var _ldrXP;
   var _mcDeadHead;
   var _pbXP;
   var _mcList;
   var _oItems;
   var addToQueue;
   var api;
   static var MAX_DROPS_DISPLAYED = 10;
   function GameResultPlayer()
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
      var _loc6_ = !_global.isNaN(oItem.xp) && oItem.maxxp > 0;
      var _loc7_ = oItem.xpLocked == true;
      this._lblName.text = oItem.name;
      this._lblLevel.text = oItem.level;
      this._ldrLockXp._visible = _loc7_;
      this._pbXP._visible = _loc6_ && !_loc7_;
      if(this._pbXP._visible)
      {
         this._pbXP.enabled = true;
         _loc5_.showExperience(this._pbXP,oItem);
      }
      var _loc8_ = !_loc7_ && oItem.xpMultiplicator > 1;
      this._ldrXP.contentPath = !_loc8_ ? "" : "BonusXPx" + oItem.xpMultiplicator;
      this._ldrXP._visible = _loc8_;
      // Un gain nul s'écrit « 0 » ; le serveur laisse vide celui des monstres et des perdants (EMU129-445)
      this._lblWinXP.text = !_loc7_ ? _loc5_.formatNumber(oItem.winxp,"") : "";
      this._lblGuildXP.text = oItem.guildxp != 0 ? _loc5_.formatNumber(oItem.guildxp,"") : "";
      this._lblMountXP.text = oItem.mountxp != 0 ? _loc5_.formatNumber(oItem.mountxp,"") : "";
      this._lblKama.text = _loc5_.formatNumber(oItem.kama,"");
      this._ldrGuild.contentPath = !oItem.bDead ? dofus.Constants.GUILDS_MINI_PATH + oItem.gfx + ".swf" : "";
      this._mcDeadHead._visible = oItem.bDead;
      _loc5_.showItems(this,oItem.items,MAX_DROPS_DISPLAYED);
   }
   function clear()
   {
      this._lblName.text = this._lblLevel.text = this._lblWinXP.text = "";
      this._lblGuildXP.text = this._lblMountXP.text = this._lblKama.text = "";
      this._pbXP._visible = this._ldrXP._visible = this._ldrLockXp._visible = this._mcDeadHead._visible = false;
      this._ldrGuild.contentPath = "";
      dofus.graphics.gapi.ui.gameresult.GameResultRow.showItems(this,new Array(),MAX_DROPS_DISPLAYED);
   }
   function init()
   {
      super.init(false);
      this.api = _global.API;
      this._mcDeadHead._visible = this._pbXP._visible = this._ldrLockXp._visible = false;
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
      _loc2_.listen(this,this._ldrXP);
      _loc2_.listen(this,this._ldrLockXp);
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
            _loc4_ = dofus.graphics.gapi.ui.gameresult.GameResultRow.getExperienceText(this._oItems);
            break;
         case this._ldrXP:
            _loc4_ = this.api.lang.getText("EXPERIENCE_POINT_MULTIPLICATOR",[this._oItems.xpMultiplicator]);
            break;
         case this._ldrLockXp:
            _loc4_ = this.api.lang.getText("XP_IS_LOCKED_TOOLTIP");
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
