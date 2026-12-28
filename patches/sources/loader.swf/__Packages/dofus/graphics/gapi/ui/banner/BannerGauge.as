// Cercle de la barre du bas, comme dans Dofus Retro (EMU129-134) : hors combat, une jauge au choix entoure
// l'illustration, qui s'agrandit et la recouvre sous la souris. En combat, le cercle est le chrono du tour.
class dofus.graphics.gapi.ui.banner.BannerGauge
{
   var api;
   var _banner;
   var _oPlayer;
   var _bEnlarged;
   static var MODES = ["none","xp","xpcurrentjob","xpmount","pods","energy"];
   static var COLORS = {xp:8298148,xpcurrentjob:10441125,xpmount:8298148,pods:16737792,energy:10994717};
   static var PLAYER_EVENTS = ["xpChanged","levelChanged","currentWeightChanged","maxWeightChanged","energyChanged","energyMaxChanged","mountChanged","currentJobChanged"];
   function BannerGauge(oBanner)
   {
      this._banner = oBanner;
      this.api = oBanner.api;
      this._oPlayer = this.api.datacenter.Player;
      this._bEnlarged = false;
      var i = 0;
      while(i < PLAYER_EVENTS.length)
      {
         this._oPlayer.addEventListener(PLAYER_EVENTS[i],this);
         i = i + 1;
      }
      this._oPlayer.Jobs.addEventListener("modelChanged",this);
      Mouse.addListener(this);
   }
   function get mode()
   {
      return this.api.kernel.OptionsManager.getOption("BannerGaugeMode");
   }
   function setMode(sMode)
   {
      this.api.kernel.OptionsManager.setOption("BannerGaugeMode",sMode);
      this.update();
   }
   // Toute donnée du joueur arrive par ici. Un même paquet en change plusieurs : la jauge attend qu'elles y soient toutes.
   function handleEvent(oEvent)
   {
      if(this._banner._name == undefined)
      {
         this.destroy();
         return undefined;
      }
      this._banner.addToQueue({object:this,method:this.update});
   }
   function destroy()
   {
      Mouse.removeListener(this);
      this._oPlayer.Jobs.removeEventListener("modelChanged",this);
      var i = 0;
      while(i < PLAYER_EVENTS.length)
      {
         this._oPlayer.removeEventListener(PLAYER_EVENTS[i],this);
         i = i + 1;
      }
   }
   function update()
   {
      this.updateIllustration();
      if(this.api.datacenter.Game.isFight || this._oPlayer.XP == undefined)
      {
         return undefined;
      }
      var sMode = this.mode;
      this.draw(sMode != "none" ? this.getPercent(sMode) : 0,COLORS[sMode]);
   }
   function draw(nPercent, nColor)
   {
      var ccChrono = this._banner._ccChrono;
      var nAngle = nPercent * 3.6;
      ccChrono.setMovieClipColor(ccChrono._mcLeft.bg_mc,nColor);
      ccChrono.setMovieClipColor(ccChrono._mcRight.bg_mc,nColor);
      ccChrono.setRtation(ccChrono._mcRight,Math.min(nAngle,180));
      ccChrono.setRtation(ccChrono._mcLeft,Math.max(nAngle - 180,0));
   }
   // L'illustration prend tout le cercle quand elle n'a rien à laisser voir
   function updateIllustration()
   {
      var bFull = !this.api.datacenter.Game.isFight && (this._bEnlarged || this.mode == "none");
      this._banner._mcXtra.setMask(!bFull ? this._banner._mcCircleXtraMask : this._banner._mcCircleXtraMaskBig);
   }
   function getPercent(sMode)
   {
      var nPercent;
      switch(sMode)
      {
         case "xp":
            nPercent = this.getProgress(this._oPlayer.XP,this._oPlayer.XPlow,this._oPlayer.XPhigh);
            break;
         case "xpcurrentjob":
            var oJob = this._oPlayer.currentJob;
            nPercent = this.getProgress(oJob.xp,oJob.xpMin,oJob.xpMax);
            break;
         case "xpmount":
            var oMount = this._oPlayer.mount;
            nPercent = this.getProgress(oMount.xp,oMount.xpMin,oMount.xpMax);
            break;
         case "pods":
            nPercent = this.getProgress(this._oPlayer.currentWeight,0,this._oPlayer.maxWeight);
            break;
         case "energy":
            nPercent = this.getProgress(this._oPlayer.Energy,0,this._oPlayer.EnergyMax);
      }
      return nPercent;
   }
   function getProgress(nValue, nMin, nMax)
   {
      var nPercent = Math.floor((nValue - nMin) / (nMax - nMin) * 100);
      if(_global.isNaN(nPercent) || nMax <= nMin)
      {
         return 0;
      }
      return Math.max(0,Math.min(100,nPercent));
   }
   function onMouseMove()
   {
      if(this._banner._name == undefined)
      {
         this.destroy();
         return undefined;
      }
      var bEnlarged = this.isUnderMouse();
      if(bEnlarged != this._bEnlarged)
      {
         this._bEnlarged = bEnlarged;
         this.updateIllustration();
      }
   }
   // Le cercle entier, jauge comprise
   function isUnderMouse()
   {
      return this.isDiscUnderMouse(this._banner._mcCircleXtraMaskBig);
   }
   // Le centre, là où l'illustration se voit quand la jauge l'entoure
   function isIllustrationUnderMouse()
   {
      return this.isDiscUnderMouse(this._banner._mcCircleXtraMask);
   }
   function isDiscUnderMouse(mcDisc)
   {
      var oBounds = mcDisc.getBounds(this._banner);
      var nRadius = (oBounds.xMax - oBounds.xMin) / 2;
      var nX = this._banner._xmouse - (oBounds.xMin + oBounds.xMax) / 2;
      var nY = this._banner._ymouse - (oBounds.yMin + oBounds.yMax) / 2;
      return nX * nX + nY * nY < nRadius * nRadius;
   }
   function showMenu()
   {
      var oLang = this.api.lang;
      var oTexts = {none:oLang.getText("DISABLE"),xp:oLang.getText("WORD_XP"),xpcurrentjob:oLang.getText("WORD_XP") + " " + oLang.getText("JOB"),xpmount:oLang.getText("WORD_XP") + " " + oLang.getText("MOUNT"),pods:oLang.getText("WEIGHT"),energy:oLang.getText("ENERGY")};
      var oMenu = this.api.ui.createPopupMenu();
      var i = 0;
      while(i < MODES.length)
      {
         oMenu.addItem(oTexts[MODES[i]],this,this.setMode,[MODES[i]],this.mode != MODES[i]);
         i = i + 1;
      }
      oMenu.show(_root._xmouse,_root._ymouse,true);
   }
}
