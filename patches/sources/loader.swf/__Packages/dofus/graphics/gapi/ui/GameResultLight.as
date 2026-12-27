class dofus.graphics.gapi.ui.GameResultLight extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   // Fin de combat compacte de Dofus Retro (EMU129-138) : les gains du joueur, au-dessus de la barre du bas
   var _btnCross;
   var _btnMaximize;
   var _ldrCollector;
   var _mcChallengesPlacer;
   var _mcRollOver;
   var _oData;
   var _parent;
   var _sdStars;
   var _winBackground;
   var addToQueue;
   var api;
   var attachMovie;
   var gapi;
   var getNextHighestDepth;
   var unloadThis;
   static var CLASS_NAME = "GameResultLight";
   static var CHALLENGE_SIZE = 17;
   static var CHALLENGE_GAP = 5;
   function GameResultLight()
   {
      super();
   }
   function set data(oData)
   {
      this._oData = oData;
   }
   function init()
   {
      super.init(false,CLASS_NAME);
      this._sdStars._visible = false;
      this._mcChallengesPlacer._visible = false;
   }
   function callClose()
   {
      this.unloadThis();
      return true;
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initData});
      this.gapi.unloadLastUIAutoHideComponent();
   }
   function initTexts()
   {
      this._winBackground.title = this.api.lang.getText("GAME_RESULTS_SMALL");
      if(this._oData.fightType == 0 && this._oData.bonus > 0)
      {
         this._sdStars.value = this._oData.bonus;
         this._sdStars._visible = true;
      }
   }
   function addListeners()
   {
      this._btnCross.addEventListener("click",this);
      this._btnMaximize.addEventListener("click",this);
      this._sdStars.addEventListener("over",this);
      this._sdStars.addEventListener("out",this);
      this._ldrCollector.addEventListener("over",this);
      this._ldrCollector.addEventListener("out",this);
      this._mcRollOver.onRollOver = function()
      {
         this._parent.over({target:this});
      };
      this._mcRollOver.onRollOut = function()
      {
         this._parent.out({target:this});
      };
   }
   function initData()
   {
      var _loc2_ = this._oData.fightType == 1 && this.api.datacenter.Player.rank.enable ? "UI_FightResultTeamLightPVP" : "UI_FightResultTeamLight";
      this.attachMovie(_loc2_,"_tCurrentPlayer",10,{dataProvider:this._oData.playerResults});
      if(this._oData.collectors[0].items.length > 0)
      {
         this._ldrCollector.enabled = true;
         this._ldrCollector.contentPath = dofus.Constants.GUILDS_MINI_PATH + "6000.swf";
      }
      this.showChallenges(this._oData.challenges);
   }
   function showChallenges(aChallenges)
   {
      var _loc3_ = 0;
      var _loc4_;
      while(_loc3_ < aChallenges.length)
      {
         _loc4_ = this.attachMovie("ChallengeIcon","fci" + _loc3_,this.getNextHighestDepth(),{challenge:aChallenges[_loc3_],displayUiOnClick:aChallenges[_loc3_].canOpenAchievement == true,displayTextField:false});
         _loc4_._width = _loc4_._height = CHALLENGE_SIZE;
         _loc4_._x = this._mcChallengesPlacer._x - (aChallenges.length - 1 - _loc3_) * (CHALLENGE_SIZE + CHALLENGE_GAP);
         _loc4_._y = this._mcChallengesPlacer._y;
         _loc3_ = _loc3_ + 1;
      }
   }
   function click(oEvent)
   {
      if(oEvent.target === this._btnMaximize)
      {
         this.api.kernel.OptionsManager.setOption("UseLightEndFightUI",false);
         this.api.kernel.GameManager.showFightResults(this._oData);
      }
      this.callClose();
   }
   function over(oEvent)
   {
      var _loc3_;
      switch(oEvent.target)
      {
         case this._sdStars:
            _loc3_ = this.api.lang.getText("GAME_RESULTS_BONUS_TOOLTIP",[this._sdStars.value]);
            break;
         case this._mcRollOver:
            _loc3_ = this.api.lang.getText("TURNS_NUMBER") + " : <b>" + this._oData.rounds + "</b>\n" + this.api.lang.getText("DURATION") + " : " + this.api.kernel.GameManager.getDurationString(this._oData.duration,true);
            break;
         case this._ldrCollector:
            _loc3_ = this.api.lang.getText("TAX_COLLECTOR_HAS_HARVEST") + " :\n\n" + dofus.graphics.gapi.ui.gameresult.GameResultRow.getItemsText(this._oData.collectors[0].items);
            break;
         default:
            return;
      }
      this.gapi.showTooltip(_loc3_,oEvent.target,-20);
   }
   function out(oEvent)
   {
      this.gapi.hideTooltip();
   }
}
