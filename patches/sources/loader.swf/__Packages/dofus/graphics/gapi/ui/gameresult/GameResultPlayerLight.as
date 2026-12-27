class dofus.graphics.gapi.ui.gameresult.GameResultPlayerLight extends ank.gapi.core.UIBasicComponent
{
   var _lblKama;
   var _lblWinXP;
   var _ldrAllDrop;
   var _ldrLockXp;
   var _ldrXP;
   var _pbXP;
   var _mcList;
   var _oItems;
   var addToQueue;
   var api;
   static var MAX_DROPS_DISPLAYED = 8;
   function GameResultPlayerLight()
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
      var _loc6_ = oItem.xpLocked == true;
      var _loc7_ = oItem.xpMultiplicator > 1;
      this._ldrLockXp._visible = _loc6_;
      this._ldrXP.contentPath = !_loc7_ ? "UI_QuestXP" : "BonusXPx" + oItem.xpMultiplicator;
      this._ldrXP._visible = this._lblWinXP._visible = !_loc6_;
      this._pbXP._visible = !_loc6_ && (!_global.isNaN(oItem.xp) && oItem.maxxp > 0);
      if(this._pbXP._visible)
      {
         this._pbXP.enabled = true;
         _loc5_.showExperience(this._pbXP,oItem);
      }
      this._lblWinXP.text = _loc5_.formatNumber(oItem.winxp,"0");
      this._lblKama.text = _loc5_.formatNumber(oItem.kama,"0");
      _loc5_.showItems(this,oItem.items,MAX_DROPS_DISPLAYED);
   }
   function init()
   {
      super.init(false);
      this.api = _global.API;
      this._ldrLockXp._visible = false;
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
         case this._ldrXP:
            if(this._oItems.xpMultiplicator > 1)
            {
               _loc4_ = this.api.lang.getText("EXPERIENCE_POINT_MULTIPLICATOR",[this._oItems.xpMultiplicator]);
               break;
            }
         case this._pbXP:
            _loc4_ = this.getExperienceText();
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
   // La fenêtre compacte n'a pas de colonne pour la guilde et la monture : leur part est dans l'infobulle
   function getExperienceText()
   {
      var _loc2_ = dofus.graphics.gapi.ui.gameresult.GameResultRow;
      var _loc3_ = this.api.lang.getText("WORD_XP");
      var _loc4_ = _loc2_.getExperienceText(this._oItems) + "\n";
      _loc4_ += "\n" + _loc3_ + " " + this.api.lang.getText("XP_GUILD") + " : " + _loc2_.formatNumber(this._oItems.guildxp,"0");
      return _loc4_ + "\n" + _loc3_ + " " + this.api.lang.getText("XP_MOUNT") + " : " + _loc2_.formatNumber(this._oItems.mountxp,"0");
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
