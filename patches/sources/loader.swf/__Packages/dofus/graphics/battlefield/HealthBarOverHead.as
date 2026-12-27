class dofus.graphics.battlefield.HealthBarOverHead extends dofus.graphics.battlefield.AbstractTextOverHead
{
   // Vitalité en barre de vie au survol d'un combattant, comme dans Dofus Retro (EMU129-61)
   var _mcHealth;
   var _nFrom;
   var _nLP;
   var _nStart;
   var _oSprite;
   var _txtName;
   var addPvpGfxEffect;
   var createEmptyMovieClip;
   var createTextField;
   var drawBackground;
   var drawGfx;
   static var BAR_WIDTH = 100;
   static var BAR_HEIGHT = 15;
   static var BAR_Y = 20;
   static var ANIMATION_DELAY = 500;
   function HealthBarOverHead(oSprite, sFile, nFrame)
   {
      super();
      this.initialize();
      this.draw(oSprite,sFile,nFrame);
   }
   function initialize()
   {
      super.initialize();
      this.createTextField("_txtName",30,0,-3 + dofus.graphics.battlefield.AbstractTextOverHead.HEIGHT_SPACER,0,0);
      this._txtName.embedFonts = true;
      this.createEmptyMovieClip("_mcHealth",40);
      this._mcHealth._x = (- BAR_WIDTH) / 2;
      this._mcHealth._y = BAR_Y;
      this._mcHealth.createTextField("_txtLP",10,0,-1,BAR_WIDTH,BAR_HEIGHT + 2);
      this._mcHealth._txtLP.embedFonts = true;
      this._mcHealth._txtLP.selectable = false;
   }
   function draw(oSprite, sFile, nFrame)
   {
      this._oSprite = oSprite;
      this._txtName.autoSize = "center";
      this._txtName.text = oSprite.name;
      this._txtName.selectable = false;
      this._txtName.setTextFormat(dofus.graphics.battlefield.AbstractTextOverHead.TEXT_FORMAT);
      var _loc5_ = Math.ceil(Math.max(this._txtName.textWidth,BAR_WIDTH) + dofus.graphics.battlefield.AbstractTextOverHead.WIDTH_SPACER * 2);
      this.drawBackground(_loc5_,BAR_Y + BAR_HEIGHT + dofus.graphics.battlefield.AbstractTextOverHead.HEIGHT_SPACER,dofus.graphics.battlefield.AbstractTextOverHead.BACKGROUND_COLOR);
      if(sFile != undefined && nFrame != undefined)
      {
         this.drawGfx(sFile,nFrame);
         this.addPvpGfxEffect(oSprite.pvpGain != undefined ? oSprite.pvpGain : 0,nFrame);
      }
      this._nLP = this.getLP();
      this._nFrom = this._nLP;
      this._nStart = getTimer();
      this.drawHealth(this._nLP);
      var ref = this;
      this._mcHealth.onEnterFrame = function()
      {
         ref.refresh();
      };
   }
   function getLP()
   {
      return Math.max(0,Number(this._oSprite.LP));
   }
   function refresh()
   {
      // La barre suit les dégâts et les soins reçus pendant le survol
      var _loc2_ = this.getLP();
      if(_loc2_ != this._nLP)
      {
         this._nFrom = this._nLP;
         this._nLP = _loc2_;
         this._nStart = !_global.API.kernel.OptionsManager.getOption("AnimateHPBar") ? getTimer() - ANIMATION_DELAY : getTimer();
      }
      if(this._nFrom == this._nLP)
      {
         return undefined;
      }
      var _loc3_ = Math.min(1,(getTimer() - this._nStart) / ANIMATION_DELAY);
      this.drawHealth(this._nFrom + (this._nLP - this._nFrom) * _loc3_);
      if(_loc3_ == 1)
      {
         this._nFrom = this._nLP;
      }
   }
   function getBarWidth(nLP)
   {
      var _loc3_ = Number(this._oSprite.LPmax);
      if(!(_loc3_ > 0))
      {
         return 0;
      }
      return Math.min(BAR_WIDTH,Math.round(nLP / _loc3_ * BAR_WIDTH));
   }
   function drawHealth(nShown)
   {
      var _loc3_ = this.getBarWidth(nShown);
      var _loc4_ = Math.min(_loc3_,this.getBarWidth(this._nLP));
      this._mcHealth.clear();
      this.fillBar(0,0,BAR_WIDTH,BAR_HEIGHT,4005648);
      // Vie qui vient d'être perdue
      this.fillBar(_loc4_,0,_loc3_ - _loc4_,BAR_HEIGHT,16763904);
      this.fillBar(0,0,_loc4_,BAR_HEIGHT,13369344);
      this.fillBar(0,0,_loc4_,5,16724736);
      this._mcHealth.lineStyle(1,11141137,100);
      this._mcHealth.moveTo(0,0);
      this._mcHealth.lineTo(BAR_WIDTH,0);
      this._mcHealth.lineTo(BAR_WIDTH,BAR_HEIGHT);
      this._mcHealth.lineTo(0,BAR_HEIGHT);
      this._mcHealth.lineTo(0,0);
      this._mcHealth.lineStyle();
      this._mcHealth._txtLP.text = String(this._nLP);
      this._mcHealth._txtLP.setTextFormat(dofus.graphics.battlefield.AbstractTextOverHead.TEXT_FORMAT);
   }
   function fillBar(nX, nY, nWidth, nHeight, nColor)
   {
      if(nWidth <= 0)
      {
         return undefined;
      }
      this._mcHealth.beginFill(nColor,100);
      this._mcHealth.moveTo(nX,nY);
      this._mcHealth.lineTo(nX + nWidth,nY);
      this._mcHealth.lineTo(nX + nWidth,nY + nHeight);
      this._mcHealth.lineTo(nX,nY + nHeight);
      this._mcHealth.lineTo(nX,nY);
      this._mcHealth.endFill();
   }
}
