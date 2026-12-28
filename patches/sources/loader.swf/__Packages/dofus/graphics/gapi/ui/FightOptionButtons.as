class dofus.graphics.gapi.ui.FightOptionButtons extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _btnBlockJoiner;
   var _btnBlockJoinerExceptParty;
   var _btnBlockSpectators;
   var _btnFlag;
   var _btnHelp;
   var _btnTactic;
   var _btnToggleSprites;
   var addToQueue;
   var api;
   var attachMovie;
   var gapi;
   var getNextHighestDepth;
   static var CLASS_NAME = "FightOptionButtons";
   static var MOVED_DOWN_OFFSET = 40;
   var _bMovedDown = false;
   function FightOptionButtons()
   {
      super();
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function createChildren()
   {
      // Bouton du mode tactique, à gauche des autres comme dans Dofus Retro (EMU129-137)
      this._btnTactic = this.attachMovie("Button","_btnTactic",this.getNextHighestDepth(),{_x:642,_y:this._btnFlag._y,backgroundUp:"UI_FightOptionTacticModeUp",backgroundDown:"UI_FightOptionTacticModeDown",toggle:true,styleName:"none"});
      this._btnTactic.setSize(15,15);
      if(dofus.graphics.gapi.ui.Timeline.isUp && this.api.ui.getUIComponent("Timeline") != undefined)
      {
         this.setMovedDown(true);
      }
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initData});
   }
   function addListeners()
   {
      this._btnFlag.addEventListener("click",this);
      this._btnFlag.addEventListener("over",this);
      this._btnFlag.addEventListener("out",this);
      this._btnBlockJoinerExceptParty.addEventListener("click",this);
      this._btnBlockJoinerExceptParty.addEventListener("over",this);
      this._btnBlockJoinerExceptParty.addEventListener("out",this);
      this._btnBlockJoiner.addEventListener("click",this);
      this._btnBlockJoiner.addEventListener("over",this);
      this._btnBlockJoiner.addEventListener("out",this);
      this._btnHelp.addEventListener("click",this);
      this._btnHelp.addEventListener("over",this);
      this._btnHelp.addEventListener("out",this);
      this._btnBlockSpectators.addEventListener("click",this);
      this._btnBlockSpectators.addEventListener("over",this);
      this._btnBlockSpectators.addEventListener("out",this);
      this._btnToggleSprites.addEventListener("click",this);
      this._btnToggleSprites.addEventListener("over",this);
      this._btnToggleSprites.addEventListener("out",this);
      this._btnTactic.addEventListener("click",this);
      this._btnTactic.addEventListener("over",this);
      this._btnTactic.addEventListener("out",this);
   }
   function initData()
   {
      var _loc2_ = this.api.datacenter.Game.isSpectator;
      this._btnTactic.selected = this.api.network.Game._bModoTactico == true;
      this._btnToggleSprites.selected = this.api.datacenter.Game.isCreatureMode == true;
      this._btnBlockSpectators._visible = !_loc2_;
      this._btnFlag._visible = !_loc2_;
      this._btnBlockJoiner._visible = !_loc2_;
      this._btnHelp._visible = !_loc2_;
      this._btnToggleSprites._visible = _loc2_;
      if(_loc2_)
      {
         this._btnBlockJoinerExceptParty._visible = false;
         this._btnTactic._x = 722;
         return undefined;
      }
      if(this.api.datacenter.Game.isRunning)
      {
         this.onGameRunning();
         return undefined;
      }
      if(!this.api.datacenter.Player.inParty)
      {
         this._btnBlockJoinerExceptParty._visible = false;
         this._btnTactic._x = 642;
      }
      else
      {
         this._btnTactic._x = 622;
         this._btnBlockJoinerExceptParty.selected = this.api.kernel.OptionsManager.getOption("FightGroupAutoLock");
         if(this._btnBlockJoinerExceptParty.selected)
         {
            this.api.network.Fights.blockJoinerExceptParty();
         }
      }
   }
   function onGameRunning()
   {
      this._btnBlockJoinerExceptParty._visible = false;
      this._btnBlockJoiner._visible = false;
      this._btnHelp._visible = false;
      this._btnToggleSprites._visible = true;
      this._btnTactic._x = !this.api.datacenter.Game.isSpectator ? 662 : 722;
   }
   function setMovedDown(bMovedDown)
   {
      if(this._bMovedDown == bMovedDown)
      {
         return undefined;
      }
      this._bMovedDown = bMovedDown;
      var _loc3_ = [this._btnFlag,this._btnBlockSpectators,this._btnHelp,this._btnBlockJoiner,this._btnBlockJoinerExceptParty,this._btnToggleSprites,this._btnTactic];
      var _loc4_ = 0;
      while(_loc4_ < _loc3_.length)
      {
         _loc3_[_loc4_]._y += !bMovedDown ? - MOVED_DOWN_OFFSET : MOVED_DOWN_OFFSET;
         _loc4_ = _loc4_ + 1;
      }
   }
   function toggleTacticMode()
   {
      this._btnTactic.selected = this.api.network.Game.cambiarModoTactico();
   }
   function click(oEvent)
   {
      switch(oEvent.target)
      {
         case this._btnFlag:
            this.api.kernel.GameManager.switchToFlagSet();
            break;
         case this._btnBlockJoinerExceptParty:
            this.api.network.Fights.blockJoinerExceptParty();
            break;
         case this._btnBlockJoiner:
            this.api.network.Fights.blockJoiner();
            break;
         case this._btnHelp:
            this.api.network.Fights.needHelp();
            break;
         case this._btnBlockSpectators:
            this.api.network.Fights.blockSpectators();
            break;
         case this._btnToggleSprites:
            // Mode créature du Retro : les personnages prennent une silhouette simple (EMU129-137)
            this.api.datacenter.Game.isCreatureMode = !(this.api.datacenter.Game.isCreatureMode == true);
            this._btnToggleSprites.selected = this.api.datacenter.Game.isCreatureMode;
            this.api.gfx.creatureMode.refresh();
            break;
         case this._btnTactic:
            this.toggleTacticMode();
         default:
            return;
      }
   }
   function over(oEvent)
   {
      switch(oEvent.target)
      {
         case this._btnFlag:
            this.gapi.showTooltip(this.api.lang.getText("FLAG_INDICATOR_HELP"),this._btnFlag,-30);
            break;
         case this._btnBlockJoinerExceptParty:
            this.gapi.showTooltip(this.api.lang.getText("FIGHT_OPTION_BLOCKJOINEREXCEPTPARTY"),this._btnFlag,-30);
            break;
         case this._btnBlockJoiner:
            this.gapi.showTooltip(this.api.lang.getText("FIGHT_OPTION_BLOCKJOINER"),this._btnFlag,-30);
            break;
         case this._btnHelp:
            this.gapi.showTooltip(this.api.lang.getText("FIGHT_OPTION_HELP"),this._btnFlag,-30);
            break;
         case this._btnBlockSpectators:
            this.gapi.showTooltip(this.api.lang.getText("FIGHT_OPTION_SPECTATOR"),this._btnFlag,-30);
            break;
         case this._btnToggleSprites:
            this.gapi.showTooltip(this.api.lang.getText("FIGHT_OPTION_CREATURE"),this._btnFlag,-30);
            break;
         case this._btnTactic:
            this.gapi.showTooltip(this.api.lang.getText("TACTIC_MODE"),this._btnFlag,-30);
         default:
            return;
      }
   }
   function out(oEvent)
   {
      this.gapi.hideTooltip();
   }
}
