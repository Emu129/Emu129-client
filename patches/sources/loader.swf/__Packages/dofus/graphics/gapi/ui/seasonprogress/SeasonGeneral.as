// Onglet « Général » de la fenêtre d'une saison : une jauge ronde par objectif, leur moyenne au-dessus, et les tenues à gagner.
class dofus.graphics.gapi.ui.seasonprogress.SeasonGeneral extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _tfGlobal;
   var addToQueue;
   var api;
   var attachMovie;
   var createEmptyMovieClip;
   var createTextField;
   var gapi;
   var getNextHighestDepth;
   static var CLASS_NAME = "SeasonGeneral";
   static var BIG_X = 142;
   static var BIG_Y = 94;
   static var BIG_RADIUS = 38;
   static var SMALL_Y = 196;
   static var SMALL_X = 36;
   static var SMALL_STEP = 69;
   static var SMALL_RADIUS = 29;
   static var RING = 6;
   static var MARGIN = 2;
   static var ICON_SIZE = 32;
   static var RING_COLOR = 5063482;
   static var DISC_COLOR = 15723487;
   static var GLOBAL_COLOR = 16736512;
   static var COLORS = [8052514,15127616,10494519,5985410];
   static var STEPS = 60;
   static var OUTFITS_X = [326,398,462];
   static var OUTFITS_Y = [178,246,170];
   static var OUTFIT_ZOOM = 190;
   static var GLOW_COLOR = 14213320;
   function SeasonGeneral()
   {
      super();
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function destroy()
   {
      this.api.datacenter.Player.SeasonProgress.removeEventListener("progressChanged",this);
      this.gapi.hideTooltip();
   }
   function createChildren()
   {
      this.attachMovie("Loader","_ldrBackground",this.getNextHighestDepth(),{scaleContent:false,contentPath:dofus.graphics.gapi.ui.SeasonProgress.getArt(this.api,"general")});
      this.createTitle("_lblFollowup",8);
      this.createTitle("_lblRewards",286);
      this.createGauge("_mcGlobal",BIG_X,BIG_Y,BIG_RADIUS);
      this.createTextField("_tfGlobal",this.getNextHighestDepth(),BIG_X - 32,BIG_Y - 15,64,30);
      this._tfGlobal.selectable = false;
      this._tfGlobal.setNewTextFormat(new TextFormat("_sans",20,0,true,false,false,undefined,undefined,"center"));
      var aGauges = this.api.datacenter.Player.SeasonProgress.gauges;
      var i = 0;
      while(i < aGauges.length)
      {
         var nX = SMALL_X + i * SMALL_STEP;
         this.createGauge("_mcGauge" + i,nX,SMALL_Y,SMALL_RADIUS);
         this.attachMovie("Loader","_ldrGauge" + i,this.getNextHighestDepth(),{_x:nX - ICON_SIZE / 2,_y:SMALL_Y - ICON_SIZE / 2,scaleContent:false,contentPath:dofus.graphics.gapi.ui.SeasonProgress.getArt(this.api,"gauge" + i)});
         i = i + 1;
      }
      this.addToQueue({object:this,method:this.start});
   }
   function createTitle(sName, nX)
   {
      this.attachMovie("Label",sName,this.getNextHighestDepth(),{_x:nX,_y:8,styleName:"WhiteLeftBigBoldLabel"});
      this[sName].setSize(230,22);
   }
   function createGauge(sName, nX, nY, nRadius)
   {
      var mc = this.createEmptyMovieClip(sName,this.getNextHighestDepth());
      mc._x = nX;
      mc._y = nY;
      mc.radius = nRadius;
      mc.onRollOver = function()
      {
         this._parent.showGauge(this);
      };
      mc.onRollOut = mc.onReleaseOutside = function()
      {
         this._parent.gapi.hideTooltip();
      };
   }
   function showGauge(mc)
   {
      this.gapi.showTooltip(mc.text,mc,-20 - mc.radius,{bXLimit:true,bYLimit:true});
   }
   // La fenêtre montre ce que le serveur a déjà dit, puis lui demande où en est le joueur maintenant
   function start()
   {
      this["_lblFollowup"].text = this.api.lang.getText("TEMPORIS_FOLLOWUP");
      this["_lblRewards"].text = this.api.lang.getText("TEMPORIS_REWARDS");
      this.api.datacenter.Player.SeasonProgress.addEventListener("progressChanged",this);
      this.progressChanged();
      this.api.network.Season.askProgress();
      this.showOutfits();
   }
   function progressChanged()
   {
      var aGauges = this.api.datacenter.Player.SeasonProgress.gauges;
      var nSum = 0;
      var i = 0;
      while(i < aGauges.length)
      {
         var oGauge = aGauges[i];
         var nShare = Math.min(1,oGauge.reached / oGauge.goal);
         nSum += nShare;
         this["_mcGauge" + i].text = this.api.lang.getText(oGauge.text) + " : " + oGauge.reached + " / " + oGauge.goal;
         this.drawGauge(this["_mcGauge" + i],nShare,COLORS[i % COLORS.length]);
         i = i + 1;
      }
      var nGlobal = aGauges.length == 0 ? 0 : nSum / aGauges.length;
      this["_mcGlobal"].text = this.api.lang.getText("TEMPORIS_GLOBAL_PROGRESS");
      this.drawGauge(this["_mcGlobal"],nGlobal,GLOBAL_COLOR);
      this._tfGlobal.text = Math.floor(nGlobal * 100) + "%";
   }
   function drawGauge(mc, nShare, nColor)
   {
      mc.clear();
      this.drawDisc(mc,mc.radius + MARGIN,1,RING_COLOR);
      if(nShare > 0)
      {
         this.drawDisc(mc,mc.radius,nShare,nColor);
      }
      this.drawDisc(mc,mc.radius - RING,1,DISC_COLOR);
   }
   // Une part de disque, depuis le haut et dans le sens des aiguilles d'une montre
   function drawDisc(mc, nRadius, nShare, nColor)
   {
      mc.beginFill(nColor,100);
      mc.moveTo(0,nShare < 1 ? 0 : 0 - nRadius);
      var nSteps = Math.ceil(STEPS * nShare);
      var i = 0;
      while(i <= nSteps)
      {
         var nAngle = 2 * Math.PI * nShare * i / nSteps;
         mc.lineTo(nRadius * Math.sin(nAngle),(0 - nRadius) * Math.cos(nAngle));
         i = i + 1;
      }
      mc.endFill();
   }
   // Le personnage est chargé : il prend sa tenue, puis sa pose. SpriteViewer le montrerait sur un socle.
   function initialization(oEvent)
   {
      this.api.colors.addSprite(oEvent.target,oEvent.target.sprite);
      oEvent.clip._xscale = oEvent.clip._yscale = OUTFIT_ZOOM;
      this.addToQueue({object:oEvent.clip,method:oEvent.clip.attachMovie,params:["StaticR","mcAnim",10]});
   }
   // <dessin>:<coiffe>,<cape>,<bouclier>|…
   function showOutfits()
   {
      var aOutfits = this.api.lang.getText("TEMPORIS_" + this.api.datacenter.Player.SeasonProgress.episode + "_OUTFITS").split("|");
      var i = 0;
      while(i < aOutfits.length)
      {
         var aOutfit = aOutfits[i].split(":");
         var aItems = aOutfit[1].split(",");
         var oSprite = new ank.battlefield.datacenter.Sprite("outfit" + i,ank.battlefield.mc.Sprite,dofus.Constants.CLIPS_PERSOS_PATH + aOutfit[0] + ".swf",undefined,5);
         // Rien en main ni en familier
         oSprite.accessories = [undefined,new dofus.datacenter.Accessory(Number(aItems[0])),new dofus.datacenter.Accessory(Number(aItems[1])),undefined,new dofus.datacenter.Accessory(Number(aItems[2]))];
         this.attachMovie("Loader","_ldrOutfit" + i,this.getNextHighestDepth(),{_x:OUTFITS_X[i],_y:OUTFITS_Y[i],scaleContent:false});
         var ldrOutfit = this["_ldrOutfit" + i];
         ldrOutfit.sprite = oSprite;
         ldrOutfit.filters = [new flash.filters.GlowFilter(GLOW_COLOR,0.6,14,14,1.5)];
         ldrOutfit.addEventListener("initialization",this);
         ldrOutfit.contentPath = oSprite.gfxFile;
         i = i + 1;
      }
   }
}
