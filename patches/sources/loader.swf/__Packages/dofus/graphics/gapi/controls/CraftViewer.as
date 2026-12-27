// Liste des recettes de Dofus Retro (EMU129-143) : recherche, tranche de niveaux, recettes réalisables seulement,
// nombre d'ingrédients. Les filtres sont retenus pour chaque métier.
class dofus.graphics.gapi.controls.CraftViewer extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _btnCraftableOnly;
   var _btnResetFilters;
   var _lblFilter1;
   var _lblFilter2;
   var _lblFilterTitle;
   var _lblLevel;
   var _lblLevelBis;
   var _lblNoCraft;
   var _lblPlaceholder;
   var _lstCrafts;
   var _oFilter;
   var _oJob;
   var _parent;
   var _tiLvlMax;
   var _tiLvlMin;
   var _tiSearch;
   var addToQueue;
   var api;
   var attachMovie;
   var gapi;
   var getNextHighestDepth;
   static var CLASS_NAME = "CraftViewer";
   function CraftViewer()
   {
      super();
   }
   function set job(oJob)
   {
      this._oJob = oJob;
      this._oFilter = dofus.graphics.gapi.controls.craftviewer.RecipeFilter.of(oJob.id);
      this.addToQueue({object:this,method:this.layoutContent});
   }
   function set skill(oSkill)
   {
      var eaSkills = new ank.utils.ExtendedArray();
      eaSkills.push(oSkill);
      this.job = new dofus.datacenter.Job(this.api.datacenter.Player.currentJobID,eaSkills);
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function createChildren()
   {
      this._lstCrafts._visible = false;
      this.attachMovie("Label","_lblPlaceholder",this.getNextHighestDepth(),{_x:this._tiSearch._x,_y:this._tiSearch._y + 2,styleName:"GreyLeftSmallLabel"});
      this._lblPlaceholder.setSize(200,18);
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initTexts});
   }
   function addListeners()
   {
      var i = 0;
      while(i < dofus.graphics.gapi.controls.craftviewer.RecipeFilter.MAX_SLOTS)
      {
         this.listenToButton(this["_btnSlot" + i]);
         i = i + 1;
      }
      this.listenToButton(this._btnCraftableOnly);
      this.listenToButton(this._btnResetFilters);
      this._tiSearch.addEventListener("change",this);
      this._tiLvlMin.addEventListener("change",this);
      this._tiLvlMax.addEventListener("change",this);
   }
   function listenToButton(btn)
   {
      btn.addEventListener("click",this);
      btn.addEventListener("over",this);
      btn.addEventListener("out",this);
   }
   function initTexts()
   {
      this._tiSearch.restrict = dofus.graphics.gapi.controls.inventory.ItemSearch.ALLOWED_CHARACTERS;
      this._tiSearch.text = this._oFilter.query;
      this._lblPlaceholder.text = this.api.lang.getText("SEARCH");
      this._lblPlaceholder._visible = this._oFilter.query.length == 0;
      this._lblFilterTitle.text = this.api.lang.getText("FILTER");
      this._lblLevel.text = this.api.lang.getText("LEVEL");
      this._lblLevelBis.text = this.api.lang.getText("TO_RANGE");
      this._lblFilter1.text = this.api.lang.getText("CRAFTABLE");
      this._lblFilter2.text = this.api.lang.getText("CRAFT_COMPOSANT");
      this._tiLvlMin.text = String(this._oFilter.minLevel);
      this._tiLvlMax.text = String(this._oFilter.maxLevel);
   }
   function layoutContent()
   {
      if(this._oJob == undefined)
      {
         return undefined;
      }
      var i = 0;
      while(i < dofus.graphics.gapi.controls.craftviewer.RecipeFilter.MAX_SLOTS)
      {
         this["_btnSlot" + i].selected = this._oFilter.slots[i];
         i = i + 1;
      }
      this._btnCraftableOnly.selected = this._oFilter.craftableOnly;
      var eaCrafts = this._oJob.crafts;
      var eaShown = new ank.utils.ExtendedArray();
      var j = 0;
      while(j < eaCrafts.length)
      {
         if(this._oFilter.accepts(eaCrafts[j],this.api.datacenter.Player))
         {
            eaShown.push(eaCrafts[j]);
         }
         j = j + 1;
      }
      this._lstCrafts._visible = eaShown.length != 0;
      this._lblNoCraft.text = eaShown.length != 0 ? "" : this.api.lang.getText("NO_CRAFT_AVAILABLE");
      if(eaShown.length != 0)
      {
         eaShown.sort(dofus.graphics.gapi.controls.craftviewer.RecipeFilter.compare);
         this._lstCrafts.dataProvider = eaShown;
      }
   }
   function craftItem(oItem)
   {
      this._parent.addCraft(oItem.unicID);
   }
   function click(oEvent)
   {
      switch(oEvent.target)
      {
         case this._btnCraftableOnly:
            this._oFilter.craftableOnly = oEvent.target.selected;
            break;
         case this._btnResetFilters:
            this._oFilter.reset();
            this.initTexts();
            break;
         default:
            this._oFilter.slots[this.slotOf(oEvent.target)] = oEvent.target.selected;
      }
      this.layoutContent();
   }
   function slotOf(btn)
   {
      return Number(btn._name.substr(8));
   }
   function over(oEvent)
   {
      var sText;
      switch(oEvent.target)
      {
         case this._btnCraftableOnly:
            sText = this.api.lang.getText("CRAFT_ONLY_POSSIBLE_FILTER");
            break;
         case this._btnResetFilters:
            sText = this.api.lang.getText("FILTER_RESET");
            break;
         default:
            sText = this.api.lang.getText("CRAFT_SLOT_FILTER",[this.slotOf(oEvent.target) + 1]);
      }
      this.gapi.showTooltip(sText,oEvent.target,-20);
   }
   function out(oEvent)
   {
      this.gapi.hideTooltip();
   }
   function change(oEvent)
   {
      var RecipeFilter = dofus.graphics.gapi.controls.craftviewer.RecipeFilter;
      var sQuery = this._tiSearch.text;
      var nMin = RecipeFilter.readLevel(this._tiLvlMin.text,RecipeFilter.MIN_LEVEL);
      var nMax = RecipeFilter.readLevel(this._tiLvlMax.text,RecipeFilter.MAX_LEVEL);
      this._lblPlaceholder._visible = sQuery.length == 0;
      if(sQuery == this._oFilter.query && nMin == this._oFilter.minLevel && nMax == this._oFilter.maxLevel)
      {
         return undefined;
      }
      this._oFilter.query = sQuery;
      this._oFilter.minLevel = nMin;
      this._oFilter.maxLevel = nMax;
      this.layoutContent();
   }
}
