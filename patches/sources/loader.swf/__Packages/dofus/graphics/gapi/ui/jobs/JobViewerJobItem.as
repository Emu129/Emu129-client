class dofus.graphics.gapi.ui.jobs.JobViewerJobItem extends ank.gapi.core.UIBasicComponent
{
   // Ligne de la liste des métiers, reprise de la fenêtre « Mes métiers » de Dofus Retro (EMU129-44)
   var _circleBg;
   var _lblName;
   var _lbLevel;
   var _ldrIcon;
   var _mcList;
   var _mcXP;
   var _oJob;
   var addToQueue;
   var createEmptyMovieClip;
   static var MAX_LEVEL = 100;
   static var KNOWN_ALPHA = 100;
   static var UNKNOWN_ALPHA = 50;
   static var XP_COLOR = 16736512;
   static var XP_DEPTH = 5;
   static var XP_RADIUS = 20;
   static var XP_THICKNESS = 3;
   static var XP_STEPS = 40;
   function JobViewerJobItem()
   {
      super();
   }
   function set list(mcList)
   {
      this._mcList = mcList;
   }
   function setValue(bUsed, sSuggested, oItem)
   {
      if(bUsed)
      {
         this._oJob = oItem;
         var _loc5_ = oItem.level != undefined;
         var _loc6_ = this._mcList.gapi.api.lang;
         this._lblName.text = oItem.name;
         this._lbLevel.text = !_loc5_ ? _loc6_.getText("UNKNOW_JOB") : _loc6_.getText("LEVEL") + " " + oItem.level;
         this._ldrIcon.contentPath = oItem.iconFile;
         this._ldrIcon._alpha = !_loc5_ ? dofus.graphics.gapi.ui.jobs.JobViewerJobItem.UNKNOWN_ALPHA : dofus.graphics.gapi.ui.jobs.JobViewerJobItem.KNOWN_ALPHA;
         this.showParts(true);
         this.drawXP();
      }
      else if(this._lblName.text != undefined)
      {
         this._oJob = undefined;
         this._lblName.text = "";
         this._lbLevel.text = "";
         this._ldrIcon.contentPath = "";
         this.showParts(false);
         this.drawXP();
      }
   }
   function init()
   {
      super.init(false);
      this.showParts(false);
   }
   function createChildren()
   {
      this._mcXP = this.createEmptyMovieClip("_mcXP",dofus.graphics.gapi.ui.jobs.JobViewerJobItem.XP_DEPTH);
      this.addToQueue({object:this,method:this.addListeners});
      this.drawXP();
   }
   function addListeners()
   {
      this._ldrIcon.addEventListener("over",this);
      this._ldrIcon.addEventListener("out",this);
   }
   function showParts(bShow)
   {
      this._circleBg._visible = bShow;
      this._ldrIcon._visible = bShow;
   }
   function progress()
   {
      if(this._oJob.level == undefined)
      {
         return 0;
      }
      if(this._oJob.level >= dofus.graphics.gapi.ui.jobs.JobViewerJobItem.MAX_LEVEL)
      {
         return 1;
      }
      var _loc2_ = (this._oJob.xp - this._oJob.xpMin) / (this._oJob.xpMax - this._oJob.xpMin);
      return _global.isNaN(_loc2_) ? 0 : Math.max(0,Math.min(1,_loc2_));
   }
   function drawXP()
   {
      // Anneau d'expérience autour de l'icône, à partir du haut (composant CircleBar du Retro, absent du 1.29)
      this._mcXP.clear();
      var _loc2_ = Math.round(this.progress() * dofus.graphics.gapi.ui.jobs.JobViewerJobItem.XP_STEPS);
      if(_loc2_ == 0)
      {
         return undefined;
      }
      var _loc3_ = dofus.graphics.gapi.ui.jobs.JobViewerJobItem.XP_RADIUS;
      var _loc4_ = this._circleBg._x + this._circleBg._width / 2;
      var _loc5_ = this._circleBg._y + this._circleBg._height / 2;
      this._mcXP.lineStyle(dofus.graphics.gapi.ui.jobs.JobViewerJobItem.XP_THICKNESS,dofus.graphics.gapi.ui.jobs.JobViewerJobItem.XP_COLOR,100);
      this._mcXP.moveTo(_loc4_,_loc5_ - _loc3_);
      var _loc6_ = 1;
      var _loc7_;
      while(_loc6_ <= _loc2_)
      {
         _loc7_ = 2 * Math.PI * _loc6_ / dofus.graphics.gapi.ui.jobs.JobViewerJobItem.XP_STEPS;
         this._mcXP.lineTo(_loc4_ + _loc3_ * Math.sin(_loc7_),_loc5_ - _loc3_ * Math.cos(_loc7_));
         _loc6_ = _loc6_ + 1;
      }
   }
   function over(oEvent)
   {
      if(this._oJob.level == undefined)
      {
         return undefined;
      }
      var _loc3_ = this._mcList.gapi.api.lang.getConfigText("THOUSAND_SEPARATOR");
      this._mcList.gapi.showTooltip(new ank.utils.ExtendedString(this._oJob.xp).addMiddleChar(_loc3_,3) + " / " + new ank.utils.ExtendedString(this._oJob.xpMax).addMiddleChar(_loc3_,3),oEvent.target,-20);
   }
   function out(oEvent)
   {
      this._mcList.gapi.hideTooltip();
   }
}
