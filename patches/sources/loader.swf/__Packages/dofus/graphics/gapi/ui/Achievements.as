// Fenêtre des succès de Dofus Retro (EMU129-62) : les catégories à gauche, leurs succès à droite, et une page d'ensemble
class dofus.graphics.gapi.ui.Achievements extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _aItems;
   var _bExpand;
   var _btnClose;
   var _btnHideCompletedAchievements;
   var _btnReset;
   var _lblCategories;
   var _lblNoAchievementsFound;
   var _lstCategories;
   var _mcFooter;
   var _mcList;
   var _mcPlacer;
   var _mcSynthesis;
   var _nListHeight;
   var _nSearchInterval;
   var _nSelectedID;
   var _nShownAchievementID;
   var _oSearch;
   var _sbScrollbar;
   var _tiSearch;
   var _winBg;
   var addToQueue;
   var api;
   var createEmptyMovieClip;
   var gapi;
   var getNextHighestDepth;
   // Succès sous la souris, pour le clic droit
   var overAchievement;
   var unloadThis;
   static var CLASS_NAME = "Achievements";
   static var SCROLL_BY = 25;
   static var MAXIMUM_RESULTS = 50;
   static var MINIMUM_CHARACTERS = 3;
   static var SEARCH_DELAY = 300;
   // Textes des objectifs sans accents ni majuscules, gardés d'une recherche à l'autre
   static var _oObjectiveTexts = {};
   function Achievements()
   {
      super();
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function get manager()
   {
      return this.api.datacenter.Player.Achievements;
   }
   function callClose()
   {
      this.unloadThis();
      return true;
   }
   function destroy()
   {
      this.gapi.hideTooltip();
      _global.clearInterval(this._nSearchInterval);
      Mouse.removeListener(this);
      this.manager.removeEventListener("achievementFinished",this);
   }
   // Sur la page d'ensemble, ou sur un succès. bExpand : montrer aussi ses objectifs.
   static function open(nAchievementID, bExpand)
   {
      var oUI = _global.API.ui;
      var mcWindow = oUI.getUIComponent("Achievements");
      if(mcWindow == undefined)
      {
         oUI.loadUIAutoHideComponent("Achievements","Achievements",{_nShownAchievementID:nAchievementID,_bExpand:bExpand != false});
      }
      else
      {
         mcWindow.showAchievement(nAchievementID,bExpand != false);
      }
   }
   function createChildren()
   {
      this._mcSynthesis._visible = false;
      this._sbScrollbar._visible = false;
      this._mcFooter._visible = false;
      this._lblNoAchievementsFound._visible = false;
      this._mcPlacer._visible = false;
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initData});
   }
   function initTexts()
   {
      this._winBg.title = this.api.lang.getText("ACHIEVEMENTS");
      this._lblCategories.text = this.api.lang.getText("CATEGORIES");
      this._lblNoAchievementsFound.text = this.api.lang.getText("NO_ACHIEVEMENTS_FOUND");
   }
   function addListeners()
   {
      this._btnClose.addEventListener("click",this);
      this._btnReset.addEventListener("click",this);
      this._btnReset.addEventListener("over",this);
      this._btnReset.addEventListener("out",this);
      this._btnHideCompletedAchievements.addEventListener("click",this);
      this._btnHideCompletedAchievements.addEventListener("over",this);
      this._btnHideCompletedAchievements.addEventListener("out",this);
      this._lstCategories.addEventListener("itemSelected",this);
      this._sbScrollbar.addEventListener("scroll",this);
      this.manager.addEventListener("achievementFinished",this);
      ank.utils.MouseEvents.addListener(this);
      this._oSearch = new dofus.graphics.gapi.controls.SearchField(this,this.api,this._tiSearch,MINIMUM_CHARACTERS,"SEARCH_MINIMUM_CHARACTERS");
      this._oSearch.addListeners(true);
   }
   function initData()
   {
      this._lstCategories.dataProvider = this.manager.getMainCategories();
      if(this._nShownAchievementID != undefined)
      {
         this.showAchievement(this._nShownAchievementID,this._bExpand);
      }
      else
      {
         this.selectCategory(dofus.datacenter.achievements.Category.SYNTHESIS);
      }
   }
   // --- Catégories
   function findCategory(nCategoryID)
   {
      var eaCategories = this._lstCategories.dataProvider;
      var i = 0;
      while(i < eaCategories.length)
      {
         if(eaCategories[i].ID == nCategoryID)
         {
            return i;
         }
         i = i + 1;
      }
      return -1;
   }
   // Une seule catégorie est dépliée à la fois
   function expandCategory(nCategoryID)
   {
      var eaCategories = new ank.utils.ExtendedArray();
      var eaCurrent = this._lstCategories.dataProvider;
      var i = 0;
      while(i < eaCurrent.length)
      {
         var oCategory = eaCurrent[i];
         if(!oCategory.isSubcategory)
         {
            oCategory.isExpanded = oCategory.ID == nCategoryID;
            eaCategories.push(oCategory);
            if(oCategory.isExpanded)
            {
               var aSubcategories = this.manager.getSubcategories(oCategory);
               var j = 0;
               while(j < aSubcategories.length)
               {
                  eaCategories.push(aSubcategories[j]);
                  j = j + 1;
               }
            }
         }
         i = i + 1;
      }
      this._lstCategories.dataProvider = eaCategories;
   }
   function selectCategory(nCategoryID)
   {
      this.clearSearch();
      this.openCategory(nCategoryID);
   }
   function openCategory(nCategoryID)
   {
      var oText = this.api.lang.getAchievementCategory(nCategoryID);
      var oShown = this._lstCategories.dataProvider[this.findCategory(nCategoryID)];
      if(oText.s.length > 0)
      {
         if(oShown.isExpanded)
         {
            // Second clic : la catégorie se replie
            this.expandCategory(undefined);
            this._lstCategories.selectedIndex = this.findCategory(nCategoryID);
            this._nSelectedID = undefined;
            this.showAchievements([]);
            return undefined;
         }
         this.expandCategory(nCategoryID);
         // Sa première sous-catégorie s'ouvre avec elle
         nCategoryID = this._lstCategories.dataProvider[this.findCategory(nCategoryID) + 1].ID;
      }
      else if(oText.p == -1)
      {
         this.expandCategory(undefined);
      }
      else if(oShown == undefined)
      {
         this.expandCategory(oText.p);
      }
      this._nSelectedID = nCategoryID;
      var nIndex = this.findCategory(nCategoryID);
      this._lstCategories.selectedIndex = nIndex;
      if(nCategoryID == dofus.datacenter.achievements.Category.SYNTHESIS)
      {
         this.showSynthesis();
      }
      else
      {
         this.showAchievements(this.manager.getByCategory(nCategoryID,this._btnHideCompletedAchievements.selected));
      }
   }
   // --- Page de droite
   function showSynthesis()
   {
      this.clearList();
      this._lblNoAchievementsFound._visible = false;
      this._mcFooter._visible = false;
      this._mcSynthesis._visible = true;
      this._mcSynthesis.setMask(this._mcPlacer);
      this._mcSynthesis.show(this._lstCategories.dataProvider);
      this._sbScrollbar.scrollPosition = 0;
      this.refreshScrollbar();
   }
   function clearList()
   {
      this.overAchievement = undefined;
      this._mcList.removeMovieClip();
      this._aItems = [];
      this._nListHeight = 0;
   }
   function showAchievements(aAchievements)
   {
      this.clearList();
      this._mcSynthesis._visible = false;
      this._mcList = this.createEmptyMovieClip("_mcList",this.getNextHighestDepth());
      this._mcList._x = this._mcPlacer._x;
      this._mcList._y = this._mcPlacer._y;
      this._mcList.setMask(this._mcPlacer);
      var i = 0;
      while(i < aAchievements.length)
      {
         this._aItems.push(this._mcList.attachMovie("AchievementItem","_mcAchievement" + aAchievements[i].ID,i,{_oAchievement:aAchievements[i],_mcWindow:this,_bExpanded:false}));
         i = i + 1;
      }
      this._lblNoAchievementsFound._visible = aAchievements.length == 0;
      this._sbScrollbar.scrollPosition = 0;
      this.layoutItems();
   }
   function layoutItems()
   {
      var nY = 0;
      var i = 0;
      while(i < this._aItems.length)
      {
         this._aItems[i]._y = nY;
         nY += this._aItems[i].totalHeight;
         i = i + 1;
      }
      this._nListHeight = nY;
      // Trait qui ferme la liste quand elle ne remplit pas la page
      this._mcFooter._visible = nY > 0 && nY < this._mcPlacer._height;
      this._mcFooter._y = this._mcPlacer._y + nY;
      this.refreshScrollbar();
   }
   function refreshScrollbar()
   {
      var nPageHeight = this._mcPlacer._height;
      var nHeight = !this._mcSynthesis._visible ? this._nListHeight : this._mcSynthesis.contentHeight;
      var nMaximum = nHeight - nPageHeight;
      var nPosition = this._sbScrollbar.scrollPosition;
      this._sbScrollbar._visible = nMaximum > 0;
      if(nMaximum > 0)
      {
         this._sbScrollbar.setScrollProperties(nMaximum * nPageHeight / nHeight,0,nMaximum);
         this._sbScrollbar.scrollPosition = Math.min(nPosition,nMaximum);
      }
      else
      {
         this._sbScrollbar.scrollPosition = 0;
      }
      this.scroll();
   }
   function scroll()
   {
      var mcPage = !this._mcSynthesis._visible ? this._mcList : this._mcSynthesis;
      mcPage._y = this._mcPlacer._y - (!this._sbScrollbar._visible ? 0 : this._sbScrollbar.scrollPosition);
   }
   function onMouseWheel(nDelta, mc)
   {
      if(this._sbScrollbar._visible && String(mc._target).indexOf(this._target) != -1 && String(mc._target).indexOf(this._lstCategories._target) == -1)
      {
         this._sbScrollbar.scrollPosition -= nDelta <= 0 ? - SCROLL_BY : SCROLL_BY;
      }
   }
   // Ouvre la catégorie du succès et le fait défiler sous les yeux
   function showAchievement(nAchievementID, bExpand)
   {
      var oAchievement = this.manager.getAchievement(nAchievementID);
      if(oAchievement == undefined)
      {
         this.selectCategory(dofus.datacenter.achievements.Category.SYNTHESIS);
         return undefined;
      }
      var mcItem = this._mcList["_mcAchievement" + nAchievementID];
      if(mcItem == undefined)
      {
         this.clearSearch();
         if(oAchievement.isFinished)
         {
            this._btnHideCompletedAchievements.selected = false;
         }
         this.openCategory(oAchievement.categoryID);
         mcItem = this._mcList["_mcAchievement" + nAchievementID];
      }
      if(bExpand && !mcItem.isExpanded)
      {
         mcItem.toggle();
         this.layoutItems();
      }
      if(this._sbScrollbar._visible)
      {
         this._sbScrollbar.scrollPosition = Math.min(mcItem._y,this._nListHeight - this._mcPlacer._height);
         this.scroll();
      }
   }
   // --- Recherche
   function clearSearch()
   {
      _global.clearInterval(this._nSearchInterval);
      if(this._tiSearch.text.length > 0)
      {
         this._oSearch.clear();
      }
   }
   // La saisie finie, la recherche passe sur tous les succès
   function refreshSearch()
   {
      _global.clearInterval(this._nSearchInterval);
      if(!this._oSearch.isActive)
      {
         this.openCategory(dofus.datacenter.achievements.Category.SYNTHESIS);
         return undefined;
      }
      this._nSearchInterval = _global.setInterval(this,"search",SEARCH_DELAY);
   }
   function search()
   {
      _global.clearInterval(this._nSearchInterval);
      var aIDs = this.manager.getSortedIDs(this.api.lang.getAchievements());
      var aFound = [];
      var i = 0;
      while(i < aIDs.length && aFound.length < MAXIMUM_RESULTS)
      {
         var oAchievement = this.manager.getAchievement(aIDs[i]);
         if(!(this._btnHideCompletedAchievements.selected && oAchievement.isFinished) && this.matches(oAchievement))
         {
            aFound.push(oAchievement);
         }
         i = i + 1;
      }
      this._nSelectedID = undefined;
      this._lstCategories.selectedIndex = -1;
      this.showAchievements(aFound);
   }
   // Le nom du succès, ou le texte d'un de ses objectifs
   function matches(oAchievement)
   {
      if(this._oSearch.accepts(oAchievement.name))
      {
         return true;
      }
      var aObjectiveIDs = this.api.lang.getAchievement(oAchievement.ID).o;
      var i = 0;
      while(i < aObjectiveIDs.length)
      {
         var nObjectiveID = aObjectiveIDs[i];
         if(_oObjectiveTexts[nObjectiveID] == undefined)
         {
            _oObjectiveTexts[nObjectiveID] = dofus.utils.TextSearch.normalize(new dofus.datacenter.achievements.Objective(nObjectiveID).description);
         }
         if(this._oSearch.acceptsNormalized(_oObjectiveTexts[nObjectiveID]))
         {
            return true;
         }
         i = i + 1;
      }
      return false;
   }
   // --- Évènements
   function achievementFinished(oEvent)
   {
      var eaCategories = this._lstCategories.dataProvider;
      var nIndex = this._lstCategories.selectedIndex;
      var i = 0;
      while(i < eaCategories.length)
      {
         eaCategories[i].refresh();
         i = i + 1;
      }
      this._lstCategories.dataProvider = eaCategories;
      this._lstCategories.selectedIndex = nIndex;
      if(this._mcSynthesis._visible)
      {
         this._mcSynthesis.show(eaCategories);
      }
   }
   function itemSelected(oEvent)
   {
      this.selectCategory(oEvent.row.item.ID);
   }
   function click(oEvent)
   {
      switch(oEvent.target)
      {
         case this._btnClose:
            this.callClose();
            break;
         case this._btnReset:
            if(this._tiSearch.text.length > 0)
            {
               this.selectCategory(dofus.datacenter.achievements.Category.SYNTHESIS);
            }
            break;
         case this._btnHideCompletedAchievements:
            if(this._oSearch.isActive)
            {
               this.search();
            }
            else if(this._nSelectedID != undefined && this._nSelectedID != dofus.datacenter.achievements.Category.SYNTHESIS)
            {
               this.openCategory(this._nSelectedID);
            }
         default:
            return;
      }
   }
   function over(oEvent)
   {
      var sText = oEvent.target != this._btnReset ? "ACHIEVEMENTS_HIDE_COMPLETED" : "RESET_SEARCH";
      this.gapi.showTooltip(this.api.lang.getText(sText),oEvent.target,-20);
   }
   function out()
   {
      this.gapi.hideTooltip();
   }
   function onRightClick()
   {
      if(this.overAchievement == undefined)
      {
         return false;
      }
      var oMenu = this.api.ui.createPopupMenu();
      oMenu.addStaticItem(this.overAchievement.name);
      oMenu.addItem(this.api.lang.getText("CLICK_TO_INSERT"),this.api.kernel.GameManager,this.api.kernel.GameManager.insertAchievementInChat,[this.overAchievement]);
      oMenu.show(_root._xmouse,_root._ymouse);
      return true;
   }
}
