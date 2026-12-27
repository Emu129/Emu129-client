class dofus.graphics.gapi.controls.ConquestStatsViewer extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _btnDisgraceSanction;
   var _btnTogglePvP;
   var _lblBonus;
   var _lblBonusTitle;
   var _lblDishonour;
   var _lblHonour;
   var _btnInformation;
   var _btnStartHunt;
   var _btnToggleHuntFinder;
   var _lblBadLevel;
   var _lblCommander;
   var _lblCommanderName;
   var _lblHunt;
   var _mcCharacter;
   var _mcHuntShield;
   var _lblMalusTitle;
   var _lblType;
   var _lstBonuses;
   var _mcBonusInteractivity;
   var _mcDishonour;
   var _mcHonour;
   var _mcMalusInteractivity;
   var _oRank;
   var _parent;
   var _pbDishonour;
   var _pbHonour;
   var addToQueue;
   var api;
   var gapi;
   static var CLASS_NAME = "ConquestStatsViewer";
   // La recherche de traque remplace le texte d'aide, passé dans l'infobulle du « ? » (Dofus Retro, EMU129-146)
   static var HUNT_LEVEL = 50;
   static var MERCENARY_ALIGNMENT = 3;
   function ConquestStatsViewer()
   {
      super();
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function createChildren()
   {
      // Le personnage a une image par camp : sans arrêt, elles défileraient
      this._mcCharacter.gotoAndStop(1);
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initData});
   }
   function addListeners()
   {
      this._btnTogglePvP.addEventListener("click",this);
      this._btnTogglePvP.addEventListener("over",this);
      this._btnTogglePvP.addEventListener("out",this);
      this._btnDisgraceSanction.addEventListener("click",this);
      this._btnDisgraceSanction.addEventListener("over",this);
      this._btnDisgraceSanction.addEventListener("out",this);
      this.api.datacenter.Player.addEventListener("rankChanged",this);
      this.api.datacenter.Conquest.addEventListener("bonusChanged",this);
      this._btnInformation.addEventListener("over",this);
      this._btnInformation.addEventListener("out",this);
      if(this.canHunt)
      {
         this._btnToggleHuntFinder.addEventListener("click",this);
         this._btnStartHunt.addEventListener("click",this);
         this.api.datacenter.Player.addEventListener("huntMatchmakingStatusChanged",this);
         this.api.datacenter.Player.addEventListener("alignmentChanged",this);
      }
      var ref = this;
      this._mcBonusInteractivity.onRollOver = function()
      {
         ref.over({target:this});
      };
      this._mcBonusInteractivity.onRollOut = function()
      {
         ref.out({target:this});
      };
      this._mcMalusInteractivity.onRollOver = function()
      {
         ref.over({target:this});
      };
      this._mcMalusInteractivity.onRollOut = function()
      {
         ref.out({target:this});
      };
   }
   function initTexts()
   {
      this._lblHonour.text = this.api.lang.getText("HONOUR_POINTS");
      this._lblDishonour.text = this.api.lang.getText("DISGRACE_POINTS");
      this._lblBonus.text = this.api.lang.getText("ALIGNED_AREA_MODIFICATORS");
      this._lblType.text = this.api.lang.getText("TYPE");
      this._lblBonusTitle.text = this.api.lang.getText("BONUS");
      this._lblMalusTitle.text = this.api.lang.getText("MALUS");
      this._lblHunt.text = this.api.lang.getText("HUNT_FINDER");
      this._mcHuntShield._visible = !this.canHunt;
      if(this.canHunt)
      {
         this._lblCommander.text = this.api.lang.getText("YOUR_COMMANDER");
         this._btnStartHunt.label = this.api.lang.getText("HUNT_START_BUTTON");
         this.updateHuntButtons();
      }
      else
      {
         this._btnStartHunt._visible = false;
         this._btnToggleHuntFinder._visible = false;
         this._lblBadLevel.text = this.api.lang.getText("LEVEL_NEED_TO_BOOST",[HUNT_LEVEL]);
      }
   }
   function get canHunt()
   {
      return this.api.datacenter.Player.Level >= HUNT_LEVEL;
   }
   function updateHuntButtons()
   {
      var oStatus = this.api.datacenter.Player.huntMatchmakingStatus;
      this._btnStartHunt._visible = oStatus.isTargetFound == true;
      this._btnToggleHuntFinder._visible = !this._btnStartHunt._visible;
      this._btnToggleHuntFinder.label = this.api.lang.getText(oStatus.isActive != true ? "HUNT_START_FINDER" : "HUNT_STOP_FINDER");
   }
   function huntMatchmakingStatusChanged(oEvent)
   {
      this.updateHuntButtons();
   }
   function alignmentChanged(oEvent)
   {
      var nAlignment = oEvent.alignment.index;
      if(nAlignment == 0 || nAlignment == MERCENARY_ALIGNMENT)
      {
         this._mcCharacter.gotoAndStop(1);
         this._lblCommanderName.text = "-";
      }
      else
      {
         this._mcCharacter.gotoAndStop(nAlignment + 1);
         this._lblCommanderName.text = this.api.lang.getText("COMMANDER_ALIGN_" + nAlignment);
      }
   }
   function searchHunt()
   {
      if(this.api.datacenter.Game.isFight)
      {
         this.api.kernel.showMessage(undefined,this.api.lang.getText("ERROR_91"),"ERROR_CHAT");
         return undefined;
      }
      if(!this.api.datacenter.Player.rank.enable)
      {
         this.api.network.Game.enabledPVPMode(true);
      }
      this.api.network.Game.toggleHuntSearch();
   }
   function yes(oEvent)
   {
      if(oEvent.target._name == "AskYesNoToggleHuntFinder")
      {
         this.searchHunt();
      }
   }
   function initData()
   {
      this.api.network.Conquest.getAlignedBonus();
      this.rankChanged({rank:this.api.datacenter.Player.rank});
      if(this.canHunt)
      {
         this.alignmentChanged({alignment:this.api.datacenter.Player.alignment});
      }
   }
   function updateBonus()
   {
      var _loc2_ = new ank.utils.ExtendedArray();
      var _loc3_ = this.api.datacenter.Conquest.alignBonus;
      var _loc4_ = this.api.datacenter.Conquest.rankMultiplicator;
      var _loc5_ = this.api.datacenter.Conquest.alignMalus;
      _loc2_.push({type:this.api.lang.getText("EXPERIMENT"),bonus:(_loc4_.drop != 0 ? "+" + _loc3_.xp * _loc4_.xp + "% (" + _loc3_.xp + "% x" + _loc4_.xp + ")" : "0%"),malus:_loc5_.xp + "%"});
      _loc2_.push({type:this.api.lang.getText("COLLECT"),bonus:(_loc4_.drop != 0 ? "+" + _loc3_.recolte * _loc4_.recolte + "% (" + _loc3_.recolte + "% x" + _loc4_.recolte + ")" : "0%"),malus:_loc5_.recolte + "%"});
      _loc2_.push({type:this.api.lang.getText("LOOT"),bonus:(_loc4_.drop != 0 ? "+" + _loc3_.drop * _loc4_.drop + "% (" + _loc3_.drop + "% x" + _loc4_.drop + ")" : "0%"),malus:_loc5_.drop + "%"});
      this._lstBonuses.dataProvider = _loc2_;
   }
   function bonusChanged(oEvent)
   {
      this.updateBonus();
   }
   function rankChanged(oEvent)
   {
      this._oRank = oEvent.rank;
      var _loc3_ = this.api.lang.getGradeHonourPointsBounds(this._oRank.value);
      this._pbHonour.maximum = !_global.isNaN(_loc3_.max) ? _loc3_.max : 0;
      this._pbHonour.minimum = !_global.isNaN(_loc3_.min) ? _loc3_.min : 0;
      this._pbHonour.value = !_global.isNaN(this._oRank.honour) ? this._oRank.honour : 0;
      this._mcHonour.onRollOver = function()
      {
         this._parent.gapi.showTooltip(new ank.utils.ExtendedString(this._parent._oRank.honour).addMiddleChar(this._parent.api.lang.getConfigText("THOUSAND_SEPARATOR"),3) + " / " + new ank.utils.ExtendedString(this._parent._pbHonour.maximum).addMiddleChar(this._parent.api.lang.getConfigText("THOUSAND_SEPARATOR"),3),this,-10);
      };
      this._mcHonour.onRollOut = function()
      {
         this._parent.gapi.hideTooltip();
      };
      this._pbDishonour.maximum = this.api.lang.getMaxDisgracePoints();
      this._pbDishonour.value = this._oRank.disgrace;
      this._mcDishonour.onRollOver = function()
      {
         this._parent.gapi.showTooltip(new ank.utils.ExtendedString(this._parent._oRank.disgrace).addMiddleChar(this._parent.api.lang.getConfigText("THOUSAND_SEPARATOR"),3) + " / " + new ank.utils.ExtendedString(this._parent._pbDishonour.maximum).addMiddleChar(this._parent.api.lang.getConfigText("THOUSAND_SEPARATOR"),3),this,-10);
      };
      this._mcDishonour.onRollOut = function()
      {
         this._parent.gapi.hideTooltip();
      };
      var _loc4_;
      if(this._oRank.enable && this._lblHunt.text != undefined)
      {
         _loc4_ = this.api.datacenter.Player.alignment.index;
         this._btnTogglePvP.label = this.api.lang.getText("DISABLE_PVP_SHORT");
      }
      else if(this._lblHunt.text != undefined)
      {
         this._btnTogglePvP.label = this.api.lang.getText("ENABLE_PVP_SHORT");
      }
      this._btnDisgraceSanction._visible = this.api.datacenter.Player.rank.disgrace > 0;
   }
   function click(oEvent)
   {
      switch(oEvent.target)
      {
         case this._btnStartHunt:
            this.api.network.Game.acceptHunt();
            break;
         case this._btnToggleHuntFinder:
            if(this.api.datacenter.Player.rank.enable)
            {
               this.api.network.Game.toggleHuntSearch();
            }
            else
            {
               this.api.kernel.showMessage(undefined,this.api.lang.getText("DO_U_ATTACK_WHEN_PVP_DISABLED"),"CAUTION_YESNO",{name:"ToggleHuntFinder",listener:this});
            }
            break;
         case this._btnDisgraceSanction:
            this.api.kernel.GameManager.showDisgraceSanction();
            break;
         case this._btnTogglePvP:
            if(this.api.datacenter.Game.isFight)
            {
               this.api.kernel.showMessage(undefined,this.api.lang.getText("ERROR_91"),"ERROR_CHAT");
            }
            else if(this.api.datacenter.Player.rank.enable)
            {
               this.api.network.Game.askDisablePVPMode();
            }
            else
            {
               this.api.network.Game.onPVP("",true);
            }
         default:
            return;
      }
   }
   function over(oEvent)
   {
      switch(oEvent.target)
      {
         case this._btnTogglePvP:
            this.gapi.showTooltip(this.api.lang.getText(!this._oRank.enable ? "ENABLE_PVP" : "DISABLE_PVP"),this._btnTogglePvP,-20);
            break;
         case this._btnDisgraceSanction:
            this.gapi.showTooltip(this.api.lang.getText("DISGRACE_SANCTION_TOOLTIP"),this._btnDisgraceSanction,-20);
            break;
         case this._btnInformation:
            this.gapi.showTooltip(this.api.lang.getText("RANK_SYSTEM_INFO"),this._btnInformation,-20);
            break;
         case this._mcBonusInteractivity:
            this.gapi.showTooltip(this.api.lang.getText("CONQUEST_STATS_BONUS"),this._mcBonusInteractivity,-70);
            break;
         case this._mcMalusInteractivity:
            this.gapi.showTooltip(this.api.lang.getText("CONQUEST_STATS_MALUS"),this._mcMalusInteractivity,-40);
         default:
            return;
      }
   }
   function out(oEvent)
   {
      this.gapi.hideTooltip();
   }
}
