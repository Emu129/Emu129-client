// Fiche de caractéristiques de Dofus Retro 1.50.2 : sans les métiers, avec l'emblème de guilde, le portrait, la
// portée, les invocations, le verrou d'expérience et une infobulle sur chaque ligne. Elle remplace la fenêtre
// StatsJob du 1.29 et garde son nom d'instance.
class dofus.graphics.gapi.ui.Characteristics extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _avAlignment;
   var _btn10;
   var _btnAchievement;
   var _btnClose;
   var _btnClosePanel;
   var _btnLockExperience;
   var _btnMoreStats;
   var _ctrAlignment;
   var _ctrGuild;
   var _lblCapital;
   var _lblCapitalValue;
   var _lblCharacteristics;
   var _lblDiscernmentValue;
   var _lblEnergy;
   var _lblInitiativeValue;
   var _lblAPValue;
   var _lblLPValue;
   var _lblLPmaxValue;
   var _lblLevel;
   var _lblMPValue;
   var _lblName;
   var _lblRangeValue;
   var _lblScore;
   var _lblSummonValue;
   var _ldrCharacter;
   var _mcNoGuild;
   var _mcViewersPlacer;
   var _pbEnergy;
   var _pbXP;
   var _svStats;
   var _uiQuantity;
   var _winBg;
   var addToQueue;
   var attachMovie;
   var gapi;
   var getNextHighestDepth;
   var unloadThis;
   static var CLASS_NAME = "Characteristics";
   static var LEVEL_MAX = 200;
   static var STATS_VIEWER_EXTRA_WIDTH = 35;
   // Caractéristiques : numéro dans les paquets, nom des champs et des textes, numéro dans la fiche complète
   static var CHARACTERISTICS = [
      {id:10,label:"Force",text:"FORCE",help:"HELP_FORCE",detail:11},
      {id:11,label:"Vitality",text:"VITALITY",help:"HELP_VITALITY",detail:12},
      {id:12,label:"Wisdom",text:"WISDOM",help:"HELP_WISDOM",detail:13},
      {id:13,label:"Chance",text:"CHANCE",help:"HELP_CHANCE",detail:14},
      {id:14,label:"Agility",text:"AGILITY",help:"HELP_AGILITY",detail:15},
      {id:15,label:"Intelligence",text:"INTELLIGENCE",help:"HELP_INTELLIGENCE",detail:16}
   ];
   // Autres lignes qui ont un nom et une aide
   static var LINES = [
      {label:"Energy",text:"ENERGY",help:"HELP_ENERGY"},
      {label:"XP",text:"EXPERIMENT",help:"HELP_XP"},
      {label:"LP",text:"LIFEPOINTS",help:"HELP_LIFE"},
      {label:"AP",text:"ACTIONPOINTS",help:"HELP_ACTIONPOINTS"},
      {label:"MP",text:"MOVEPOINTS",help:"HELP_MOVEPOINTS"},
      {label:"Initiative",text:"INITIATIVE",help:"HELP_INITIATIVE"},
      {label:"Discernment",text:"DISCERNMENT",help:"HELP_DISCERNMENT"},
      {label:"Range",text:"FULL_STATS_ID17",help:"HELP_RANGE"},
      {label:"Summon",text:"MAX_SUMMON",help:"HELP_SUMMON"}
   ];
   static var PLAYER_EVENTS = ["levelChanged","xpChanged","xpLockedChanged","lpChanged","lpmaxChanged","apChanged","mpChanged","initiativeChanged","discernmentChanged","rangeChanged","summonChanged","forceXtraChanged","vitalityXtraChanged","wisdomXtraChanged","chanceXtraChanged","agilityXtraChanged","intelligenceXtraChanged","bonusPointsChanged","energyChanged","energyMaxChanged","alignmentChanged"];
   function Characteristics()
   {
      super();
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function get player()
   {
      return this.api.datacenter.Player;
   }
   function createChildren()
   {
      this._mcViewersPlacer._visible = false;
      this._btnClosePanel._visible = false;
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.initData});
      if(Key.isDown(Key.SHIFT))
      {
         this.addToQueue({object:this,method:this.toggleStats});
      }
   }
   function destroy()
   {
      this.gapi.hideTooltip();
      this._uiQuantity.callClose();
      var i = 0;
      while(i < PLAYER_EVENTS.length)
      {
         this.player.removeEventListener(PLAYER_EVENTS[i],this);
         i = i + 1;
      }
      this.api.datacenter.Game.removeEventListener("stateChanged",this);
      this.player.Achievements.removeEventListener("scoreChanged",this);
   }
   function callClose()
   {
      this.unloadThis();
      return true;
   }
   function addListeners()
   {
      var i = 0;
      while(i < PLAYER_EVENTS.length)
      {
         this.player.addEventListener(PLAYER_EVENTS[i],this);
         i = i + 1;
      }
      this.api.datacenter.Game.addEventListener("stateChanged",this);
      this._btnClose.addEventListener("click",this);
      this._btnClosePanel.addEventListener("click",this);
      this.listenTo(this._ctrAlignment);
      this.listenTo(this._ctrGuild);
      this.player.Achievements.addEventListener("scoreChanged",this);
      this.listenTo(this._btnAchievement);
      this.listenTo(this._btnLockExperience);
      this.listenTo(this._btnMoreStats);
      this.listenTo(this._pbXP);
      this.listenTo(this._pbEnergy);
      this.listenTo(this._lblLevel);
      i = 0;
      while(i < LINES.length)
      {
         this.listenTo(this["_lbl" + LINES[i].label]);
         i = i + 1;
      }
      i = 0;
      while(i < CHARACTERISTICS.length)
      {
         this.listenTo(this["_btn" + CHARACTERISTICS[i].id]);
         this.listenTo(this["_lbl" + CHARACTERISTICS[i].label]);
         this.listenTo(this["_lbl" + CHARACTERISTICS[i].label + "Value"]);
         i = i + 1;
      }
   }
   function listenTo(mcComponent)
   {
      mcComponent.enableOverEvents = true;
      mcComponent.addEventListener("click",this);
      mcComponent.addEventListener("over",this);
      mcComponent.addEventListener("out",this);
   }
   function initTexts()
   {
      this._winBg.title = this.api.lang.getText("YOUR_STATS_JOB");
      this._lblCharacteristics.text = this.api.lang.getText("CHARACTERISTICS");
      this._lblCapital.text = this.api.lang.getText("CHARACTERISTICS_POINTS");
      var i = 0;
      while(i < LINES.length)
      {
         this["_lbl" + LINES[i].label].text = this.api.lang.getText(LINES[i].text);
         i = i + 1;
      }
      i = 0;
      while(i < CHARACTERISTICS.length)
      {
         this["_lbl" + CHARACTERISTICS[i].label].text = this.api.lang.getText(CHARACTERISTICS[i].text);
         i = i + 1;
      }
      if(this.isHardcore())
      {
         this._lblEnergy._alpha = 50;
         this._lblEnergy.enableOverEvents = false;
         this._pbEnergy._alpha = 50;
         this._pbEnergy.enabled = false;
      }
   }
   function initData()
   {
      this._lblName.text = this.player.data.name;
      this.scoreChanged();
      this.levelChanged();
      this.xpChanged();
      this.xpLockedChanged();
      this.lpChanged();
      this.lpmaxChanged();
      this.apChanged();
      this.mpChanged();
      this.initiativeChanged();
      this.discernmentChanged();
      this.rangeChanged();
      this.summonChanged();
      this.energyChanged();
      this.alignmentChanged();
      this.bonusPointsChanged();
      this.updateCharacteristics();
      this.setBoostEnabled(!this.api.datacenter.Game.isFight);
      this.api.colors.addSprite(this._ldrCharacter,this.player.data);
      this._ldrCharacter.contentPath = dofus.Constants.GUILDS_FACES_PATH + this.player.Guild + this.player.Sex + ".swf";
      if(this.player.guildInfos != undefined)
      {
         this._mcNoGuild._visible = false;
         this._ctrGuild.contentPath = "SquareEmblem";
      }
   }
   function scoreChanged()
   {
      var nScore = this.player.Achievements.score;
      this._lblScore.text = ank.utils.PatternDecoder.combine(this.api.lang.getText("POINTS",[this.formatNumber(nScore)]),"n",nScore < 2);
   }
   function isHardcore()
   {
      return this.api.datacenter.Basics.aks_current_server.typeNum == dofus.datacenter.Server.SERVER_HARDCORE;
   }
   // Ligne à laquelle appartient un composant, d'après son nom ; undefined si aucune
   function findLine(aLines, sName)
   {
      var i = 0;
      while(i < aLines.length)
      {
         if(sName == "_lbl" + aLines[i].label)
         {
            return aLines[i];
         }
         i = i + 1;
      }
      return undefined;
   }
   function formatNumber(nValue)
   {
      return new ank.utils.ExtendedString(nValue).addMiddleChar(this.api.lang.getConfigText("THOUSAND_SEPARATOR"),3);
   }
   function getCostText(oBoost)
   {
      return "<b><u>" + this.api.lang.getText("COST") + " :</u> " + oBoost.cost + "</b> " + this.api.lang.getText("POUR") + " <b>" + oBoost.count + "</b>";
   }
   function getDetailText(nDetail)
   {
      var aDetails = this.player.FullStats[0];
      var i = 0;
      while(i < aDetails.length)
      {
         if(aDetails[i].id == nDetail)
         {
            var oDetail = aDetails[i];
            var nTemporary = oDetail.d + oDetail.b;
            // Points gagnés par parchemin : seules les caractéristiques de base en ont.
            var nScrolled = oDetail.a == undefined ? 0 : oDetail.a;
            return this.api.lang.getText("STAT_DETAILS",[oDetail.s - nScrolled,oDetail.i,nTemporary,oDetail.s + oDetail.i + nTemporary,nScrolled]);
         }
         i = i + 1;
      }
      return undefined;
   }
   function getTooltip(mcTarget)
   {
      var sName = mcTarget._name;
      switch(sName)
      {
         case "_ctrAlignment":
            return this.player.alignment.name;
         case "_ctrGuild":
            return this.player.guildInfos.name != undefined ? this.player.guildInfos.name : this.api.lang.getText("INLINE_VARIABLE_GUILD_ERROR");
         case "_btnAchievement":
            return this.api.lang.getText("YOUR_ACHIEVEMENTS");
         case "_btnLockExperience":
            return this.api.lang.getText("LOCK_XP_TOOLTIP");
         case "_btnMoreStats":
            return this.api.lang.getText("MORE_STATS");
         case "_lblLevel":
            return this.api.lang.getText("HELP_LEVEL");
         case "_pbXP":
            var sExperience = this.formatNumber(this.player.XP);
            if(this.player.Level < LEVEL_MAX)
            {
               sExperience += " / " + this.formatNumber(this.player.XPhigh);
            }
            return sExperience + " <b>" + this.api.lang.getText("WORD_XP") + "</b>";
         case "_pbEnergy":
            return this.formatNumber(this.player.Energy) + " / " + this.formatNumber(Math.max(10000,this.player.EnergyMax));
         default:
      }
      if(sName.substr(0,4) == "_btn")
      {
         return this.getCostText(this.player.getBoostCostAndCountForCharacteristic(Number(sName.substr(4))));
      }
      if(sName.substr(sName.length - 5) == "Value")
      {
         return this.getDetailText(this.findLine(CHARACTERISTICS,sName.substr(0,sName.length - 5)).detail);
      }
      var oLine = this.findLine(LINES,sName);
      if(oLine == undefined)
      {
         oLine = this.findLine(CHARACTERISTICS,sName);
      }
      return oLine == undefined ? undefined : this.api.lang.getText(oLine.help);
   }
   function over(oEvent)
   {
      this.gapi.showTooltip(this.getTooltip(oEvent.target),oEvent.target,-3,{bTopAlign:true});
   }
   function out()
   {
      this.gapi.hideTooltip();
   }
   function click(oEvent)
   {
      var sName = oEvent.target._name;
      switch(sName)
      {
         case "_btnClose":
            this.callClose();
            return;
         case "_btnClosePanel":
            this.closePanel();
            return;
         case "_btnAchievement":
            dofus.graphics.gapi.ui.Achievements.open();
            return;
         case "_btnMoreStats":
            this.toggleStats();
            return;
         case "_btnLockExperience":
            this.api.network.send("Au" + (!this._btnLockExperience.selected ? "0" : "1"),false);
            return;
         case "_ctrAlignment":
            if(this.player.alignment.index == 0)
            {
               this.api.kernel.showMessage(undefined,this.api.lang.getText("NEED_ALIGNMENT"),"ERROR_BOX");
            }
            else
            {
               this.toggleAlignment();
            }
            return;
         case "_ctrGuild":
            var mcBanner = this.gapi.getUIComponent("Banner");
            mcBanner.click({target:mcBanner._btnGuild});
            return;
         default:
            if(sName.substr(0,4) == "_btn")
            {
               this.boost(Number(sName.substr(4)));
            }
            return;
      }
   }
   function boost(nCharacteristic)
   {
      this.api.sounds.events.onStatsJobBoostButtonClick();
      if(!this.player.canBoost(nCharacteristic))
      {
         return undefined;
      }
      if(Key.isDown(Key.CONTROL) || Key.isDown(Key.SHIFT))
      {
         this.askBoostCount(nCharacteristic);
         return undefined;
      }
      this.sendBoost(nCharacteristic,1);
   }
   function sendBoost(nCharacteristic, nCount)
   {
      this.api.network.send("AB" + nCharacteristic + "|" + nCount);
   }
   // Ctrl ou Maj : combien de fois monter la caractéristique, sans dépasser le palier de prix en cours
   function askBoostCount(nCharacteristic)
   {
      var oBoost = this.player.getBoostCostAndCountForCharacteristic(nCharacteristic);
      this._uiQuantity.callClose();
      this._uiQuantity = this.gapi.loadUIComponent("PopupQuantityWithDescription","PopupQuantity",{value:1,min:1,max:oBoost.possibleCount,describer:this,params:{characteristic:nCharacteristic,cost:oBoost.cost,count:oBoost.count,capital:this.player.BonusPoints}});
      this._uiQuantity.addEventListener("validate",this);
   }
   // Texte de la fenêtre de quantité pour cette quantité
   function describeQuantity(nCount, oParams)
   {
      var nSpent = nCount * oParams.cost;
      return this.api.lang.getText("POPUP_QUANTITY_STATS_BOOST_DESCRIPTION",[this.getCostText(oParams),nSpent,oParams.capital - nSpent,nCount * oParams.count]);
   }
   function validate(oEvent)
   {
      if(oEvent.value > 0)
      {
         this.sendBoost(oEvent.params.characteristic,oEvent.value);
      }
   }
   function toggleStats()
   {
      var bOpened = this._svStats != undefined;
      this.closePanel();
      if(!bOpened)
      {
         this._svStats = this.openPanel("StatsViewer","_mcStats",STATS_VIEWER_EXTRA_WIDTH);
      }
   }
   function toggleAlignment()
   {
      var bOpened = this._avAlignment != undefined;
      this.closePanel();
      if(!bOpened)
      {
         this._avAlignment = this.openPanel("AlignmentViewer","_mcAlignment",0);
      }
   }
   function openPanel(sLink, sName, nExtraWidth)
   {
      var mcPanel = this.attachMovie(sLink,sName,this.getNextHighestDepth(),{_x:this._mcViewersPlacer._x,_y:this._mcViewersPlacer._y});
      this._btnClosePanel._x = this._mcViewersPlacer._x + 302 + nExtraWidth;
      this._btnClosePanel._visible = true;
      this._btnClosePanel.swapDepths(this.getNextHighestDepth());
      return mcPanel;
   }
   function closePanel()
   {
      this._svStats.removeMovieClip();
      this._avAlignment.removeMovieClip();
      delete this._svStats;
      delete this._avAlignment;
      this._btnClosePanel._visible = false;
   }
   function setBoostEnabled(bEnabled)
   {
      var i = 0;
      while(i < CHARACTERISTICS.length)
      {
         this["_btn" + CHARACTERISTICS[i].id].enabled = bEnabled;
         i = i + 1;
      }
   }
   // Valeur de chaque caractéristique et son bouton « + », caché quand le capital ne suffit pas
   function updateCharacteristics()
   {
      var nCapital = this.player.BonusPoints;
      var i = 0;
      while(i < CHARACTERISTICS.length)
      {
         var oLine = CHARACTERISTICS[i];
         var nExtra = this.player[oLine.label + "Xtra"];
         var sExtra = "";
         if(nExtra != 0)
         {
            sExtra = " (" + (nExtra <= 0 ? "" : "+") + nExtra + ")";
         }
         this["_lbl" + oLine.label + "Value"].text = this.player[oLine.label] + sExtra;
         this["_btn" + oLine.id]._visible = this.player.getBoostCostAndCountForCharacteristic(oLine.id).cost <= nCapital;
         i = i + 1;
      }
   }
   function levelChanged()
   {
      this._lblLevel.text = this.api.lang.getText("LEVEL") + " " + this.player.Level;
      this.xpChanged();
   }
   function xpChanged()
   {
      this._pbXP.minimum = this.player.XPlow;
      this._pbXP.maximum = this.player.Level < LEVEL_MAX ? this.player.XPhigh : this.player.XP;
      this._pbXP.value = this.player.XP;
   }
   function xpLockedChanged()
   {
      this._btnLockExperience.selected = this.player.isXpLocked;
   }
   function lpChanged()
   {
      this._lblLPValue.text = String(this.player.LP);
   }
   function lpmaxChanged()
   {
      this._lblLPmaxValue.text = String(this.player.LPmax);
   }
   function apChanged()
   {
      this._lblAPValue.text = String(Math.max(0,this.player.AP));
   }
   function mpChanged()
   {
      this._lblMPValue.text = String(Math.max(0,this.player.MP));
   }
   function initiativeChanged()
   {
      this._lblInitiativeValue.text = String(this.player.Initiative);
   }
   function discernmentChanged()
   {
      this._lblDiscernmentValue.text = String(this.player.Discernment);
   }
   function rangeChanged()
   {
      this._lblRangeValue.text = String(this.player.RangeModerator);
   }
   function summonChanged()
   {
      this._lblSummonValue.text = String(this.player.MaxSummonedCreatures);
   }
   function forceXtraChanged()
   {
      this.updateCharacteristics();
   }
   function vitalityXtraChanged()
   {
      this.updateCharacteristics();
   }
   function wisdomXtraChanged()
   {
      this.updateCharacteristics();
   }
   function chanceXtraChanged()
   {
      this.updateCharacteristics();
   }
   function agilityXtraChanged()
   {
      this.updateCharacteristics();
   }
   function intelligenceXtraChanged()
   {
      this.updateCharacteristics();
   }
   function bonusPointsChanged()
   {
      this._lblCapitalValue.text = String(this.player.BonusPoints);
      this.updateCharacteristics();
   }
   function energyChanged()
   {
      if(!this.isHardcore())
      {
         this._pbEnergy.maximum = this.player.EnergyMax;
         this._pbEnergy.value = this.player.Energy;
      }
   }
   function energyMaxChanged()
   {
      this.energyChanged();
   }
   function alignmentChanged()
   {
      this._ctrAlignment.contentPath = this.player.alignment.iconFile;
   }
   function stateChanged(oEvent)
   {
      this.setBoostEnabled(!(oEvent.value > 1 && oEvent.value != undefined));
   }
}
