class dofus.graphics.gapi.controls.taxcollectorsviewer.TaxCollectorsViewerItem extends ank.gapi.core.UIBasicComponent
{
   var _btnLocate;
   var _btnPlayer0;
   var _btnPlayer1;
   var _btnPlayer2;
   var _btnPlayer3;
   var _btnPlayer4;
   var _btnPlayer5;
   var _btnPlayer6;
   var _btnState;
   var _lblArea;
   var _lblAttackersCount;
   var _lblName;
   var _lblSubArea;
   var _mcBackButtons;
   var _mcCollect;
   var _mcEnterFight;
   var _mcFight;
   var _mcIsMyTaxCollector;
   var _mcList;
   var _oItem;
   var _vcTimer;
   var addToQueue;
   function TaxCollectorsViewerItem()
   {
      super();
   }
   function set list(mcList)
   {
      this._mcList = mcList;
   }
   function setValue(bUsed, sSuggested, oItem)
   {
      this._oItem.players.removeEventListener("modelChanged",this);
      this._oItem.attackers.removeEventListener("modelChanged",this);
      this._oItem = oItem;
      var _loc5_;
      var _loc6_;
      if(bUsed)
      {
         this._lblName.text = oItem.name;
         this._lblArea.text = oItem.areaName;
         this._lblSubArea.text = oItem.subareaName;
         this._btnLocate.label = "[" + oItem.coordinates + "]";
         this._btnLocate._visible = true;
         this._mcIsMyTaxCollector._visible = oItem.isMine;
         this.showStateIcon();
         if(!_global.isNaN(oItem.timer))
         {
            _loc5_ = oItem.timer - (getTimer() - oItem.timerReference);
            _loc6_ = oItem.maxTimer / 1000;
            if(_loc5_ > 0)
            {
               this._vcTimer.startTimer(_loc5_ / 1000,_loc6_);
               this.showButtonsJoin(!_global.isNaN(oItem.maxPlayerCount) ? oItem.maxPlayerCount : 0);
            }
            else
            {
               this._vcTimer.stopTimer();
               this.showButtonsJoin(0);
            }
         }
         else
         {
            this._vcTimer.stopTimer();
            this.showButtonsJoin(0);
         }
         oItem.players.addEventListener("modelChanged",this);
         oItem.attackers.addEventListener("modelChanged",this);
         this.updateAttackers();
         this.updatePlayers();
      }
      else if(this._lblName.text != undefined)
      {
         this._lblName.text = "";
         this._lblArea.text = "";
         this._lblSubArea.text = "";
         this._btnLocate._visible = false;
         this._mcIsMyTaxCollector._visible = false;
         this._mcFight._visible = false;
         this._mcEnterFight._visible = false;
         this._mcCollect._visible = false;
         this._btnState._visible = false;
         this.hideButtonsJoin();
         this._vcTimer.stopTimer();
         this._lblAttackersCount._visible = false;
      }
      else
      {
         this.hideButtonsJoin();
         this._vcTimer.stopTimer();
      }
   }
   function init()
   {
      super.init(false);
      this._mcFight._visible = false;
      this._mcEnterFight._visible = false;
      this._mcCollect._visible = false;
      this._btnState._visible = false;
      this._btnLocate._visible = false;
      this._mcIsMyTaxCollector._visible = false;
      this._lblAttackersCount._visible = false;
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.addListeners});
      this._btnPlayer0._visible = this._btnPlayer1._visible = this._btnPlayer2._visible = this._btnPlayer3._visible = this._btnPlayer4._visible = this._btnPlayer5._visible = this._btnPlayer6._visible = false;
   }
   function addListeners()
   {
      this._btnPlayer0.addEventListener("click",this);
      this._btnPlayer1.addEventListener("click",this);
      this._btnPlayer2.addEventListener("click",this);
      this._btnPlayer3.addEventListener("click",this);
      this._btnPlayer4.addEventListener("click",this);
      this._btnPlayer5.addEventListener("click",this);
      this._btnPlayer6.addEventListener("click",this);
      this._btnPlayer0.addEventListener("over",this);
      this._btnPlayer1.addEventListener("over",this);
      this._btnPlayer2.addEventListener("over",this);
      this._btnPlayer3.addEventListener("over",this);
      this._btnPlayer4.addEventListener("over",this);
      this._btnPlayer5.addEventListener("over",this);
      this._btnPlayer6.addEventListener("over",this);
      this._btnLocate.addEventListener("click",this);
      this._btnLocate.addEventListener("over",this);
      // Les attaquants se lisent en passant sur leur nombre (EMU129-144)
      this._lblAttackersCount.onRollOver = function()
      {
         this._parent.showAttackers();
      };
      this._lblAttackersCount.onRollOut = function()
      {
         this._parent.out();
      };
      this._btnState.addEventListener("over",this);
      this._btnPlayer0.addEventListener("out",this);
      this._btnPlayer1.addEventListener("out",this);
      this._btnPlayer2.addEventListener("out",this);
      this._btnPlayer3.addEventListener("out",this);
      this._btnPlayer4.addEventListener("out",this);
      this._btnPlayer5.addEventListener("out",this);
      this._btnPlayer6.addEventListener("out",this);
      this._btnLocate.addEventListener("out",this);
      this._btnState.addEventListener("out",this);
      this._vcTimer.addEventListener("endTimer",this);
   }
   function showButtonsJoin(nPlayerCount)
   {
      this._mcBackButtons._visible = true;
      var _loc3_ = 0;
      while(_loc3_ < nPlayerCount)
      {
         this["_btnPlayer" + _loc3_]._visible = true;
         _loc3_ = _loc3_ + 1;
      }
      var _loc4_ = _loc3_;
      while(_loc4_ < 7)
      {
         this["_btnPlayer" + _loc4_]._visible = false;
         _loc4_ = _loc4_ + 1;
      }
   }
   function hideButtonsJoin()
   {
      this._mcBackButtons._visible = false;
      var _loc2_ = 0;
      while(_loc2_ < 7)
      {
         this["_btnPlayer" + _loc2_]._visible = false;
         _loc2_ = _loc2_ + 1;
      }
   }
   function updatePlayers()
   {
      var _loc2_ = this._oItem.players;
      var _loc3_ = 0;
      var _loc4_;
      var _loc5_;
      while(_loc3_ < _loc2_.length)
      {
         _loc4_ = this["_btnPlayer" + _loc3_];
         _loc5_ = _loc2_[_loc3_];
         _loc4_.iconClip.data = _loc5_;
         _loc4_.iconClip.icon = !_loc5_.isPriority ? "" : "Exclamation";
         _loc4_.params = {player:_loc5_};
         _loc3_ = _loc3_ + 1;
      }
      var _loc6_ = _loc3_;
      var _loc7_;
      while(_loc6_ < 7)
      {
         _loc7_ = this["_btnPlayer" + _loc6_];
         _loc7_.iconClip.data = null;
         _loc7_.iconClip.icon = "";
         _loc7_.params = new Object();
         _loc6_ = _loc6_ + 1;
      }
   }
   function updateAttackers()
   {
      this._lblAttackersCount._visible = true;
      var _loc2_;
      if(this._oItem.state == 1)
      {
         _loc2_ = this._oItem.attackers.length;
         this._lblAttackersCount.text = String(_loc2_);
      }
      else
      {
         this._lblAttackersCount.text = "-";
      }
   }
   function showStateIcon()
   {
      this._btnState._visible = true;
      this._mcFight._visible = this._oItem.state == 2;
      this._mcEnterFight._visible = this._oItem.state == 1;
      this._mcCollect._visible = this._oItem.state == 0;
      // Le personnage sous l'icône marque les percepteurs du joueur : l'icône remonte pour lui laisser la place
      var nOffset = !this._oItem.isMine ? 0 : -8;
      this._mcCollect._y = 11.2 + nOffset;
      this._mcEnterFight._y = 9.8 + nOffset;
      this._mcFight._y = 14 + nOffset;
   }
   function click(oEvent)
   {
      var oApi = this._mcList.gapi.api;
      if(oEvent.target == this._btnLocate)
      {
         this._mcList.gapi.loadUIComponent("MapExplorer","MapExplorer",{mapID:this._oItem.mapID});
         return undefined;
      }
      if(oApi.datacenter.Player.cantInteractWithTaxCollector)
      {
         return undefined;
      }
      var oPlayer = oEvent.target.params.player;
      if(oPlayer.id == oApi.datacenter.Player.ID)
      {
         oApi.network.Guild.leaveTaxCollector(this._oItem.id);
         return undefined;
      }
      var oGuild = oApi.datacenter.Player.guildInfos;
      if(oGuild.isLocalPlayerDefender)
      {
         if(oPlayer == undefined && oGuild.defendedTaxCollectorID == this._oItem.id)
         {
            return undefined;
         }
         if(oGuild.defendedTaxCollectorID != this._oItem.id)
         {
            oApi.network.Guild.leaveTaxCollector(oGuild.defendedTaxCollectorID);
         }
      }
      // Un défenseur prioritaire peut prendre la place d'un autre : le serveur en décide
      oApi.network.Guild.joinTaxCollector(this._oItem.id,oPlayer.id);
   }
   function showAttackers()
   {
      var eaAttackers = this._oItem.attackers;
      if(!this._lblAttackersCount._visible || !(eaAttackers.length > 0))
      {
         return undefined;
      }
      var sNames = "";
      var i = 0;
      while(i < eaAttackers.length)
      {
         sNames += "\n" + eaAttackers[i].name + " (" + eaAttackers[i].level + ")";
         i = i + 1;
      }
      this._mcList.gapi.showTooltip(this._mcList.gapi.api.lang.getText("ATTACKERS") + " :" + sNames,this._lblAttackersCount,40);
   }
   function getDateText(sKey, nTime)
   {
      var oLang = this._mcList.gapi.api.lang;
      var dDate = new Date(nTime);
      if(!(nTime > 0) || dDate.getFullYear() == 1970)
      {
         return "";
      }
      return "\n" + oLang.getText(sKey,[this.twoDigits(dDate.getDate()),this.twoDigits(dDate.getMonth() + 1),dDate.getFullYear() + oLang.getTimeZoneText().z,this.twoDigits(dDate.getHours()),this.twoDigits(dDate.getMinutes())]);
   }
   function twoDigits(nValue)
   {
      return (nValue < 10 ? "0" : "") + nValue;
   }
   function getStateText()
   {
      var oLang = this._mcList.gapi.api.lang;
      var sText = oLang.getText(["TAX_IN_COLLECT","TAX_IN_ENTERFIGHT","TAX_IN_FIGHT"][this._oItem.state]);
      if(!this._oItem.showMoreInfo)
      {
         return sText;
      }
      if(this._oItem.callerName != "?")
      {
         sText += "\n" + oLang.getText("OWNER_WORD") + " : " + this._oItem.callerName;
      }
      sText += this.getDateText("TAX_COLLECTOR_START_DATE",this._oItem.startDate);
      if(this._oItem.lastHarvesterName != "?")
      {
         sText += "\n" + oLang.getText("LAST_HARVESTER_NAME") + " : " + this._oItem.lastHarvesterName;
      }
      sText += this.getDateText("TAX_COLLECTOR_LAST_DATE",this._oItem.lastHarvestDate);
      if(this._oItem.isMine)
      {
         sText += "\n\n" + oLang.getText("TAXCOLLECTOR_IS_MINE");
      }
      return sText;
   }
   function over(oEvent)
   {
      var oLang = this._mcList.gapi.api.lang;
      switch(oEvent.target._name)
      {
         case "_btnLocate":
            this._mcList.gapi.showTooltip(oLang.getText("LOCATE"),oEvent.target,-20);
            break;
         case "_btnState":
            this._mcList.gapi.showTooltip(this.getStateText(),oEvent.target,40);
            break;
         default:
            var oPlayer = oEvent.target.params.player;
            if(oPlayer != undefined)
            {
               var sText = oPlayer.name + " (" + oPlayer.level + ")";
               if(oPlayer.isPriority)
               {
                  sText += "\n" + oLang.getText("PRIORITY_DEFENDER");
               }
               this._mcList.gapi.showTooltip(sText,oEvent.target,-20);
            }
      }
   }
   function out(oEvent)
   {
      this._mcList.gapi.hideTooltip();
   }
   function endTimer(oEvent)
   {
      this._vcTimer.stopTimer();
      this.showButtonsJoin(0);
      this._oItem.state = 2;
      this.showStateIcon();
      this.updateAttackers();
      this._mcList.gapi.api.datacenter.Player.guildInfos.defendedTaxCollectorID = undefined;
   }
   function modelChanged(oEvent)
   {
      this._mcList.gapi.hideTooltip();
      this.updateAttackers();
      this.updatePlayers();
   }
}
