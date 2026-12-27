class dofus.graphics.gapi.controls.FightChallengeIcon extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _ldr;
   var _ldrState;
   var _parent;
   var addToQueue;
   var api;
   var challenge;
   var gapi;
   var onRelease;
   var onRollOut;
   var onRollOver;
   var displayUiOnClick = true;
   // Bonus du défi écrit sous l'icône, comme dans Dofus Retro
   var displayTextField = true;
   var _txtBonus;
   function FightChallengeIcon()
   {
      super();
   }
   function update()
   {
      switch(this.challenge.state)
      {
         case 1:
            this._ldrState.contentPath = "ChallengeOK";
            break;
         case 2:
            this._ldrState.contentPath = "ChallengeKO";
         default:
            return;
      }
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initCpt});
   }
   function initCpt()
   {
      this._ldr.contentPath = this.challenge.iconPath;
      this.update();
      if(this.displayTextField && this._txtBonus == undefined)
      {
         this.addBonusText();
      }
   }
   function addBonusText()
   {
      this.createTextField("_txtBonus",this.getNextHighestDepth(),0,36,38,14);
      this._txtBonus.embedFonts = true;
      this._txtBonus.selectable = false;
      this._txtBonus.text = Number(this.challenge.teamXpBonus) + Number(this.challenge.basicXpBonus) + "%";
      this._txtBonus.setTextFormat(new TextFormat("Font2",8,16777215,true,false,false,null,null,"center"));
      this._txtBonus.filters = [new flash.filters.GlowFilter(5391937,1,3,3,4,1)];
   }
   function addListeners()
   {
      if(this.displayUiOnClick)
      {
         this.onRelease = this.onEventRelease(this.api,this._parent,this,this.challenge);
      }
      this.onRollOver = this.virtualEvent(this,"over",this);
      this.onRollOut = this.virtualEvent(this,"out",this);
   }
   function onEventRelease(oApi, attachTarget, placer, challenge)
   {
      return function()
      {
         if(attachTarget.FightChallengeViewer.challenge === challenge)
         {
            MovieClip(attachTarget.FightChallengeViewer).removeMovieClip();
         }
         else
         {
            MovieClip(attachTarget.FightChallengeViewer).removeMovieClip();
            attachTarget.attachMovie("FightChallengeViewer","FightChallengeViewer",attachTarget.getNextHighestDepth(),{challenge:challenge});
         }
      };
   }
   function over(e)
   {
      var _loc3_ = this.api.lang.getFightChallenge(this.challenge.id);
      var _loc4_ = "<b>" + _loc3_.n + "</b>\n\n";
      _loc4_ += this.challenge.description + "\n\n";
      _loc4_ += this.api.lang.getText("LOOT");
      _loc4_ += " : <b>+" + (Number(this.challenge.teamDropBonus) + Number(this.challenge.basicDropBonus)) + "%</b>\n";
      _loc4_ += this.api.lang.getText("WORD_XP");
      _loc4_ += " : <b>+" + (Number(this.challenge.teamXpBonus) + Number(this.challenge.basicXpBonus)) + "%</b>\n";
      _loc4_ += this.api.lang.getText("STATE") + " : ";
      switch(this.challenge.state)
      {
         case 0:
            _loc4_ += this.api.lang.getText("CURRENT_FIGHT_CHALLENGE");
            break;
         case 1:
            _loc4_ += this.api.lang.getText("FIGHT_CHALLENGE_DONE");
            break;
         case 2:
            _loc4_ += this.api.lang.getText("FIGHT_CHALLENGE_FAILED");
      }
      this.gapi.showTooltip(_loc4_,e.target,40);
   }
   function out(e)
   {
      this.gapi.hideTooltip();
   }
   function virtualEvent(context, callback, target)
   {
      return function()
      {
         context[callback]({target:target});
      };
   }
}
