// Vignette d'une catégorie sur la page d'ensemble des succès, et celle, plus large, du total (EMU129-62)
class dofus.graphics.gapi.ui.achievements.SynthesisItem extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _lblName;
   var _lblProgress;
   var _ldrIcon;
   var _mcMask;
   var _nCategoryID;
   var _nPercent;
   var _pb;
   var _sName;
   var addToQueue;
   static var ARTWORKS_PATH = "achievements/artworks/";
   static var SHADOW_COLOR = 5327422;
   function SynthesisItem()
   {
      super();
   }
   function init()
   {
      super.init(false);
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.initData});
   }
   // Les catégories principales et leurs illustrations ont le même numéro
   function show(nCategoryID, sName, nPercent)
   {
      this._nCategoryID = nCategoryID;
      this._sName = sName;
      this._nPercent = nPercent;
      if(this._bInitialized)
      {
         this.initData();
      }
   }
   function initData()
   {
      if(this._nCategoryID == undefined)
      {
         return undefined;
      }
      this._pb.styleName = "AchievementProgressBarCategory" + this._nCategoryID;
      this._pb.value = this._nPercent;
      this._lblProgress.text = this._nPercent + "%";
      this._lblName.text = this._sName;
      this._lblName.filters = [new flash.filters.GlowFilter(SHADOW_COLOR,1,4,4,1,2)];
      this._mcMask.filters = [new flash.filters.DropShadowFilter(2,90,SHADOW_COLOR,1,4,4,0.7,2,true,false,true)];
      this._ldrIcon.contentPath = dofus.Constants.CLIPS_PATH + ARTWORKS_PATH + this._nCategoryID + ".swf";
      this._ldrIcon.addEventListener("click",this);
   }
   function click()
   {
      this.api.ui.getUIComponent("Achievements").selectCategory(this._nCategoryID);
   }
}
