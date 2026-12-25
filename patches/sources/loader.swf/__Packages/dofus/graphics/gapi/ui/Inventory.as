class dofus.graphics.gapi.ui.Inventory extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _aSelectedSuperTypes;
   var _btnClose;
   var _btnFilterEquipement;
   var _btnFilterNonEquipement;
   var _btnFilterQuest;
   var _btnFilterRessoureces;
   var _btnFilterCeremonial;
   var _btnFilterRunes;
   var _btnFilterCustomSet;
   var _csCustomSet;
   var _btnSelectedFilterButton;
   var _cbTypes;
   var _cgGrid;
   var _ctr1;
   var _ctr15;
   var _ctr16;
   var _ctrMount;
   var _ctrShield;
   var _ctrWeapon;
   var _eaDataProvider;
   var _isvItemSetViewer;
   var _itvItemViewer;
   var _lblFilter;
   var _lblKama;
   var _lblNoItem;
   var _lblWeight;
   var _livItemViewer;
   var _mcArrowAnimation;
   var _mcBottomPlacer;
   var _mcItemSetViewerPlacer;
   var _mcItvDescBg;
   var _mcItvIconBg;
   var _mcMountCross;
   var _mcTwoHandedCrossLeft;
   var _mcTwoHandedCrossRight;
   var _mcTwoHandedLink;
   var _svCharacterViewer;
   var _winBg;
   var _winLivingItems;
   var _winPreview;
   var addToQueue;
   var api;
   var attachMovie;
   var gapi;
   var getNextHighestDepth;
   var getStyle;
   var unloadThis;
   static var CLASS_NAME = "Inventory";
   static var CONTAINER_BY_TYPE = {type1:["_ctr0"],type2:["_ctr1"],type3:["_ctr2","_ctr4"],type4:["_ctr3"],type5:["_ctr5"],type6:["_ctrMount"],type8:["_ctr1"],type9:["_ctr8","_ctrMount"],type10:["_ctr6"],type11:["_ctr7"],type12:["_ctr8","_ctr16"],type13:["_ctr9","_ctr10","_ctr11","_ctr12","_ctr13","_ctr14"],type7:["_ctr15"]};
   static var SUPERTYPE_NOT_EQUIPABLE = [9,14,15,16,17,18,6,19,21,20,8,22];
   static var FILTER_EQUIPEMENT = [false,true,true,true,true,true,false,true,true,false,true,true,true,true,false];
   static var FILTER_NONEQUIPEMENT = [false,false,false,false,false,false,true,false,false,false,false,false,false,false,false];
   static var FILTER_RESSOURECES = [false,false,false,false,false,false,false,false,false,true,false,false,false,false,false];
   static var FILTER_QUEST = [false,false,false,false,false,false,false,false,false,false,false,false,false,false,true];
   // Filtres « Apparats » et « Runes », repris du client Dofus Retro 1.50.2 (EMU129-64, 65, 81) : mêmes textes que sa
   // lang (ITEM_TYPE_CEREMONIAL, RUNES), mêmes icônes (FilterIcon11 et FilterIcon10, extraites de son loader.swf dans
   // clips/retro/) et même disposition sur deux rangées que son UI_Inventory.
   static var CEREMONIAL_FILTER_TEXT = "Objet d\'apparat";
   static var CEREMONIAL_FILTER_ICON = "retro/inventory-filter-ceremonial.swf";
   var _bCeremonialFilter = false;
   static var RUNES_FILTER_TEXT = "Rune de forgemagie";
   static var RUNE_ITEM_TYPE = 78;
   static var RUNES_FILTER_ICON = "retro/inventory-filter-runes.swf";
   // Positions des boutons de filtre dans l'UI_Inventory du Retro (rangée 1, puis rangée 2).
   static var RETRO_FILTER_ROW1_Y = 76;
   static var RETRO_FILTER_ROW2_Y = 95.8;
   var _bRunesFilter = false;
   // Panneau « Équipement rapide » (EMU129-60), à la place de la grille
   static var CUSTOM_SET_X = 580.9;
   static var CUSTOM_SET_Y = 145;
   var _nSelectedTypeID = 0;
   function Inventory()
   {
      super();
   }
   function set dataProvider(eaDataProvider)
   {
      this._eaDataProvider.removeEventListener("modelChanged",this);
      this._eaDataProvider = eaDataProvider;
      this._eaDataProvider.addEventListener("modelChanged",this);
      this.modelChanged();
   }
   function showCharacterPreview(bShow)
   {
      if(bShow)
      {
         this._winPreview._visible = true;
         this._svCharacterViewer._visible = true;
         this._mcItemSetViewerPlacer._x = this._mcBottomPlacer._x;
         this._mcItemSetViewerPlacer._y = this._mcBottomPlacer._y;
         this._isvItemSetViewer._x = this._mcBottomPlacer._x;
         this._isvItemSetViewer._y = this._mcBottomPlacer._y;
      }
      else
      {
         this._winPreview._visible = false;
         this._svCharacterViewer._visible = false;
         this._mcItemSetViewerPlacer._x = this._winPreview._x;
         this._mcItemSetViewerPlacer._y = this._winPreview._y;
         this._isvItemSetViewer._x = this._winPreview._x;
         this._isvItemSetViewer._y = this._winPreview._y;
      }
   }
   function showLivingItems(bShow)
   {
      this._livItemViewer._visible = bShow;
      this._winLivingItems._visible = bShow;
      if(bShow)
      {
         this._winPreview._visible = false;
         this._svCharacterViewer._visible = false;
         this._mcItemSetViewerPlacer._x = this._mcBottomPlacer._x;
         this._mcItemSetViewerPlacer._y = this._mcBottomPlacer._y;
         this._isvItemSetViewer._x = this._mcBottomPlacer._x;
         this._isvItemSetViewer._y = this._mcBottomPlacer._y;
      }
      else
      {
         this.showCharacterPreview(this.api.kernel.OptionsManager.getOption("CharacterPreview"));
      }
   }
   function showItemInfos(oItem)
   {
      var _loc3_;
      var _loc4_;
      if(oItem == undefined)
      {
         this.hideItemViewer(true);
         this.hideItemSetViewer(true);
      }
      else
      {
         this.hideItemViewer(false);
         _loc3_ = oItem.clone();
         if(_loc3_.realGfx)
         {
            _loc3_.gfx = _loc3_.realGfx;
         }
         this._itvItemViewer.itemData = _loc3_;
         if(oItem.isFromItemSet)
         {
            _loc4_ = this.api.datacenter.Player.ItemSets.getItemAt(oItem.itemSetID);
            if(_loc4_ == undefined)
            {
               _loc4_ = new dofus.datacenter.ItemSet(oItem.itemSetID,"",[]);
            }
            this.hideItemSetViewer(false);
            this._isvItemSetViewer.itemSet = _loc4_;
         }
         else
         {
            this.hideItemSetViewer(true);
         }
      }
   }
   function init()
   {
      super.init(false,CLASS_NAME);
      this.gapi.getUIComponent("Banner").shortcuts.setCurrentTab("Items");
      this.showCharacterPreview(this.api.kernel.OptionsManager.getOption("CharacterPreview"));
      this.showLivingItems(false);
   }
   function destroy()
   {
      this.gapi.hideTooltip();
      if(this.api.datacenter.Game.isFight)
      {
         this.gapi.getUIComponent("Banner").shortcuts.setCurrentTab("Spells");
      }
   }
   function callClose()
   {
      this.unloadThis();
      return true;
   }
   function createChildren()
   {
      this._winBg.onRelease = function()
      {
      };
      this._winBg.useHandCursor = false;
      this._winLivingItems.onRelease = function()
      {
      };
      this._winLivingItems.useHandCursor = false;
      this.createExtraFilters();
      this.addToQueue({object:this,method:this.hideEpisodicContent});
      this.addToQueue({object:this,method:this.initFilter});
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initData});
      this.hideItemViewer(true);
      this.hideItemSetViewer(true);
      this._ctrShield = this._ctr15;
      this._ctrWeapon = this._ctr1;
      this._ctrMount = this._ctr16;
      this._mcTwoHandedLink._visible = false;
      this._mcTwoHandedLink.stop();
      this._mcTwoHandedCrossLeft._visible = false;
      this._mcTwoHandedCrossRight._visible = false;
      Mouse.addListener(this);
      this.api.datacenter.Player.addEventListener("kamaChanged",this);
      this.api.datacenter.Player.addEventListener("mountChanged",this);
      this.addToQueue({object:this,method:this.kamaChanged,params:[{value:this.api.datacenter.Player.Kama}]});
      this.addToQueue({object:this,method:this.mountChanged});
      this.addToQueue({object:this,method:this.initTexts});
   }
   function createExtraFilters()
   {
      // Disposition du Retro : rangée 1 = Équipement, Divers, Ressources, (Favoris), Quête ; rangée 2 = (Âmes), Runes,
      // (Cartes), Apparats, Ensembles. Les filtres entre parenthèses n'existent pas encore ici : leur place reste vide.
      this.placeFilterButton(this._btnFilterEquipement,597,RETRO_FILTER_ROW1_Y);
      this.placeFilterButton(this._btnFilterNonEquipement,619,RETRO_FILTER_ROW1_Y);
      this.placeFilterButton(this._btnFilterRessoureces,641,RETRO_FILTER_ROW1_Y);
      this.placeFilterButton(this._btnFilterQuest,685,RETRO_FILTER_ROW1_Y);
      this._lblFilter._y = 55.5;
      this._cbTypes._y = 116.6;
      this.createFilterButton("_btnFilterRunes",619,RETRO_FILTER_ROW2_Y,RUNES_FILTER_ICON);
      this.createFilterButton("_btnFilterCeremonial",663,RETRO_FILTER_ROW2_Y,CEREMONIAL_FILTER_ICON);
      this.createFilterButton("_btnFilterCustomSet",685,RETRO_FILTER_ROW2_Y);
      this._btnFilterCustomSet.icon = "UI_InventoryCustomSetIcon";
   }
   function placeFilterButton(btn, nX, nY)
   {
      btn._x = nX;
      btn._y = nY;
   }
   function createFilterButton(sName, nX, nY, sIcon)
   {
      // Même taille affichée que les boutons d'origine (posés à l'échelle dans core.swf, d'où _width et non width).
      var _loc6_ = this._btnFilterQuest;
      var _loc7_ = _loc6_._width;
      var _loc8_ = _loc6_._height;
      this.attachMovie("Button",sName,this.getNextHighestDepth(),{_x:nX,_y:nY,backgroundDown:"ButtonToggleDown",backgroundUp:"ButtonToggleUp",styleName:"FilterButton",toggle:true,label:"",icon:""});
      var _loc9_ = this[sName];
      _loc9_.setSize(_loc7_,_loc8_);
      if(sIcon == undefined)
      {
         return undefined;
      }
      // Icône chargée depuis clips/, centrée comme Button.displayIcon le fait pour une icône de la bibliothèque.
      var _loc10_ = _loc9_.createEmptyMovieClip("_mcRetroIcon",41);
      var _loc11_ = new MovieClipLoader();
      var _loc12_ = new Object();
      _loc12_.onLoadInit = function(mc)
      {
         var _loc2_ = mc.getBounds(_loc9_);
         mc._x = (_loc7_ - mc._width) / 2 - (_loc2_.xMin - mc._x);
         mc._y = (_loc8_ - mc._height) / 2 - (_loc2_.yMin - mc._y);
      };
      _loc11_.addListener(_loc12_);
      _loc11_.loadClip(dofus.Constants.CLIPS_PATH + sIcon,_loc10_);
   }
   function get customSet()
   {
      return this._csCustomSet;
   }
   function showCustomSet(bShow)
   {
      this._cgGrid._visible = !bShow;
      this._cbTypes._visible = !bShow;
      if(!bShow)
      {
         this._csCustomSet.removeMovieClip();
         delete this._csCustomSet;
      }
      else if(this._csCustomSet == undefined)
      {
         this.attachMovie("UI_CustomSet","_csCustomSet",this.getNextHighestDepth(),{_x:CUSTOM_SET_X,_y:CUSTOM_SET_Y});
      }
   }
   function isItemInFilter(oItem)
   {
      if(this._bCeremonialFilter)
      {
         return oItem.isCeremonial == true;
      }
      if(this._bRunesFilter)
      {
         return oItem.type == RUNE_ITEM_TYPE;
      }
      return this._aSelectedSuperTypes[oItem.superType] == true && !oItem.isCeremonial && oItem.type != RUNE_ITEM_TYPE;
   }
   function draw()
   {
      var _loc2_ = this.getStyle();
      this.addToQueue({object:this,method:this.setSubComponentsStyle,params:[_loc2_]});
   }
   function setSubComponentsStyle(oStyle)
   {
      this._itvItemViewer.styleName = oStyle.itenviewerstyle;
   }
   function hideEpisodicContent()
   {
      if(this.api.datacenter.Basics.aks_current_regional_version < 20)
      {
         this._ctrMount._visible = false;
         this._mcMountCross._visible = false;
      }
      else
      {
         this._ctrMount._visible = true;
      }
   }
   function addListeners()
   {
      this._cgGrid.addEventListener("dropItem",this);
      this._cgGrid.addEventListener("dragItem",this);
      this._cgGrid.addEventListener("selectItem",this);
      this._cgGrid.addEventListener("overItem",this);
      this._cgGrid.addEventListener("outItem",this);
      this._cgGrid.addEventListener("dblClickItem",this);
      this._btnFilterEquipement.addEventListener("click",this);
      this._btnFilterNonEquipement.addEventListener("click",this);
      this._btnFilterRessoureces.addEventListener("click",this);
      this._btnFilterQuest.addEventListener("click",this);
      this._btnFilterCeremonial.addEventListener("click",this);
      this._btnFilterRunes.addEventListener("click",this);
      this._btnFilterCustomSet.addEventListener("click",this);
      this._btnFilterCustomSet.addEventListener("over",this);
      this._btnFilterCustomSet.addEventListener("out",this);
      this._btnFilterEquipement.addEventListener("over",this);
      this._btnFilterNonEquipement.addEventListener("over",this);
      this._btnFilterRessoureces.addEventListener("over",this);
      this._btnFilterQuest.addEventListener("over",this);
      this._btnFilterCeremonial.addEventListener("over",this);
      this._btnFilterRunes.addEventListener("over",this);
      this._btnFilterEquipement.addEventListener("out",this);
      this._btnFilterNonEquipement.addEventListener("out",this);
      this._btnFilterRessoureces.addEventListener("out",this);
      this._btnFilterQuest.addEventListener("out",this);
      this._btnFilterCeremonial.addEventListener("out",this);
      this._btnFilterRunes.addEventListener("out",this);
      this._btnClose.addEventListener("click",this);
      this._itvItemViewer.addEventListener("useItem",this);
      this._itvItemViewer.addEventListener("destroyItem",this);
      this._itvItemViewer.addEventListener("targetItem",this);
      this._cbTypes.addEventListener("itemSelected",this);
      var _loc2_;
      var _loc3_;
      var _loc4_;
      for(var a in CONTAINER_BY_TYPE)
      {
         _loc2_ = CONTAINER_BY_TYPE[a];
         _loc3_ = 0;
         while(_loc3_ < _loc2_.length)
         {
            _loc4_ = this[_loc2_[_loc3_]];
            _loc4_.addEventListener("over",this);
            _loc4_.addEventListener("out",this);
            if(_loc4_.toolTipText == undefined)
            {
               _loc4_.toolTipText = this.api.lang.getText(_loc4_ != this._ctrMount ? "INVENTORY_" + a.toUpperCase() : "MOUNT");
            }
            _loc3_ = _loc3_ + 1;
         }
      }
   }
   function initTexts()
   {
      this._lblWeight.text = this.api.lang.getText("WEIGHT");
      this._winPreview.title = this.api.lang.getText("CHARACTER_PREVIEW",[this.api.datacenter.Player.Name]);
      this._winBg.title = this.api.lang.getText("INVENTORY");
      this._lblFilter.text = this._btnSelectedFilterButton == this._btnFilterCustomSet ? this.api.lang.getText("CUSTOM_SET") : !this._bCeremonialFilter ? (!this._bRunesFilter ? this.api.lang.getText("EQUIPEMENT") : RUNES_FILTER_TEXT) : CEREMONIAL_FILTER_TEXT;
      this._lblNoItem.text = this.api.lang.getText("SELECT_ITEM");
      this._winLivingItems.title = this.api.lang.getText("MANAGE_ITEM");
   }
   function initFilter()
   {
      this._bCeremonialFilter = false;
      this._bRunesFilter = false;
      switch(this.api.datacenter.Basics.inventory_filter)
      {
         case "customset":
            this._btnFilterCustomSet.selected = true;
            this._aSelectedSuperTypes = [];
            this._btnSelectedFilterButton = this._btnFilterCustomSet;
            this.showCustomSet(true);
            return;
         case "runes":
            this._btnFilterRunes.selected = true;
            this._aSelectedSuperTypes = [];
            this._bRunesFilter = true;
            this._btnSelectedFilterButton = this._btnFilterRunes;
            return;
         case "ceremonial":
            this._btnFilterCeremonial.selected = true;
            this._aSelectedSuperTypes = [];
            this._bCeremonialFilter = true;
            this._btnSelectedFilterButton = this._btnFilterCeremonial;
            return;
         case "nonequipement":
            this._btnFilterNonEquipement.selected = true;
            this._aSelectedSuperTypes = FILTER_NONEQUIPEMENT;
            this._btnSelectedFilterButton = this._btnFilterNonEquipement;
            return;
         case "resources":
            this._btnFilterRessoureces.selected = true;
            this._aSelectedSuperTypes = FILTER_RESSOURECES;
            this._btnSelectedFilterButton = this._btnFilterRessoureces;
            return;
         case "quest":
            this._btnFilterQuest.selected = true;
            this._aSelectedSuperTypes = FILTER_QUEST;
            this._btnSelectedFilterButton = this._btnFilterQuest;
            return;
         case "equipement":
         default:
            this._btnFilterEquipement.selected = true;
            this._aSelectedSuperTypes = FILTER_EQUIPEMENT;
            this._btnSelectedFilterButton = this._btnFilterEquipement;
            return;
      }
   }
   function initData()
   {
      this._svCharacterViewer.zoom = 250;
      this._svCharacterViewer.spriteData = ank.battlefield.datacenter.Sprite(this.api.datacenter.Player.data);
      this.dataProvider = this.api.datacenter.Player.Inventory;
   }
   function enabledFromSuperType(oItem)
   {
      var _loc3_ = oItem.superType;
      var _loc4_;
      var _loc5_;
      var _loc6_;
      var _loc8_;
      var _loc7_;
      var _loc9_;
      if(_loc3_ != undefined)
      {
         for(var k in CONTAINER_BY_TYPE)
         {
            for(var i in CONTAINER_BY_TYPE[k])
            {
               _loc4_ = this[CONTAINER_BY_TYPE[k][i]];
               _loc4_.enabled = false;
               _loc4_.selected = false;
            }
         }
         _loc5_ = this.api.lang.getItemSuperTypeText(_loc3_);
         if(_loc5_)
         {
            for(var i in CONTAINER_BY_TYPE["type" + _loc3_])
            {
               _loc6_ = this[CONTAINER_BY_TYPE["type" + _loc3_][i]];
               if(!(_loc3_ == 9 && _loc6_.contentPath == ""))
               {
                  _loc6_.enabled = true;
                  _loc6_.selected = true;
               }
            }
         }
         else
         {
            for(var i in CONTAINER_BY_TYPE["type" + _loc3_])
            {
               _loc8_ = this[CONTAINER_BY_TYPE["type" + _loc3_][i]];
               if(_loc8_.contentData == undefined)
               {
                  _loc7_ = _loc8_;
               }
               else if(_loc8_.contentData.unicID == oItem.unicID)
               {
                  return undefined;
               }
            }
            if(_loc7_ != undefined)
            {
               _loc7_.enabled = true;
               _loc7_.selected = true;
            }
         }
         if(oItem.needTwoHands)
         {
            this._mcTwoHandedCrossLeft._visible = true;
            this._mcTwoHandedCrossRight._visible = false;
            this._ctrShield.content._alpha = 30;
            this._mcTwoHandedLink.play();
            this._mcTwoHandedLink._visible = true;
         }
         if(_loc3_ == 7 && this.api.datacenter.Player.weaponItem.needTwoHands)
         {
            this._mcTwoHandedCrossLeft._visible = false;
            this._mcTwoHandedCrossRight._visible = true;
            this._ctrWeapon.content._alpha = 30;
            this._mcTwoHandedLink.play();
            this._mcTwoHandedLink._visible = true;
         }
      }
      else
      {
         for(var k in CONTAINER_BY_TYPE)
         {
            for(var i in CONTAINER_BY_TYPE[k])
            {
               _loc9_ = this[CONTAINER_BY_TYPE[k][i]];
               _loc9_.enabled = true;
               if(_loc9_.selected)
               {
                  _loc9_.selected = false;
               }
            }
         }
         if(this.api.datacenter.Player.weaponItem.needTwoHands)
         {
            this._mcTwoHandedLink.gotoAndStop(1);
            this._mcTwoHandedLink._visible = true;
            this._mcTwoHandedCrossLeft._visible = true;
         }
      }
   }
   function updateData(bOnlyGrid)
   {
      var _loc3_ = this.api.datacenter.Basics[CLASS_NAME + "_subfilter_" + this._btnSelectedFilterButton._name];
      this._nSelectedTypeID = _loc3_ != undefined ? _loc3_ : 0;
      var _loc4_ = new Object();
      if(!bOnlyGrid)
      {
         for(var k in CONTAINER_BY_TYPE)
         {
            for(var i in CONTAINER_BY_TYPE[k])
            {
               _loc4_[CONTAINER_BY_TYPE[k][i]] = true;
            }
         }
      }
      var _loc5_ = new ank.utils.ExtendedArray();
      var _loc6_ = new ank.utils.ExtendedArray();
      var _loc7_ = new Object();
      var _loc8_;
      var _loc9_;
      var _loc10_;
      var _loc11_;
      for(var k in this._eaDataProvider)
      {
         _loc8_ = this._eaDataProvider[k];
         _loc9_ = _loc8_.position;
         if(_loc9_ != -1)
         {
            if(!bOnlyGrid)
            {
               _loc10_ = this["_ctr" + _loc9_];
               _loc10_.contentData = _loc8_;
               delete _loc4_[_loc10_._name];
            }
         }
         else if(this.isItemInFilter(_loc8_))
         {
            if(_loc8_.type == this._nSelectedTypeID || this._nSelectedTypeID == 0)
            {
               _loc5_.push(_loc8_);
            }
            _loc11_ = _loc8_.type;
            if(_loc7_[_loc11_] != true)
            {
               _loc6_.push({label:this.api.lang.getItemTypeText(_loc11_).n,id:_loc11_});
               _loc7_[_loc11_] = true;
            }
         }
      }
      _loc6_.sortOn("label");
      _loc6_.splice(0,0,{label:this.api.lang.getText("WITHOUT_TYPE_FILTER"),id:0});
      this._cbTypes.dataProvider = _loc6_;
      this.setType(this._nSelectedTypeID);
      this._cgGrid.dataProvider = _loc5_;
      if(!bOnlyGrid)
      {
         for(var k in _loc4_)
         {
            if(this[k] != this._ctrMount)
            {
               this[k].contentData = undefined;
            }
         }
      }
      this.resetTwoHandClip();
   }
   function resetTwoHandClip()
   {
      this._ctrShield.content._alpha = 100;
      this._ctrWeapon.content._alpha = 100;
      this._mcTwoHandedLink.gotoAndStop(1);
      if(this.api.datacenter.Player.weaponItem.needTwoHands)
      {
         this._mcTwoHandedLink._visible = true;
         this._mcTwoHandedCrossLeft._visible = true;
         this._mcTwoHandedCrossRight._visible = false;
      }
      else
      {
         this._mcTwoHandedLink._visible = false;
         this._mcTwoHandedCrossLeft._visible = false;
         this._mcTwoHandedCrossRight._visible = false;
      }
   }
   function setType(nTypeID)
   {
      var _loc3_ = this._cbTypes.dataProvider;
      var _loc4_ = 0;
      while(_loc4_ < _loc3_.length)
      {
         if(_loc3_[_loc4_].id == nTypeID)
         {
            this._cbTypes.selectedIndex = _loc4_;
            return undefined;
         }
         _loc4_ = _loc4_ + 1;
      }
      this._nSelectedTypeID = 0;
      this._cbTypes.selectedIndex = this._nSelectedTypeID;
   }
   function canMoveItem()
   {
      var _loc2_ = this.api.datacenter.Game.isRunning;
      var _loc3_ = this.api.datacenter.Exchange != undefined;
      if(_loc2_ || _loc3_)
      {
         this.gapi.loadUIComponent("AskOk","AskOkInventory",{title:this.api.lang.getText("INFORMATIONS"),text:this.api.lang.getText("CANT_MOVE_ITEM")});
      }
      return !(_loc2_ || _loc3_);
   }
   function askDestroy(oItem, nQuantity)
   {
      var _loc4_ = this.gapi.loadUIComponent("AskYesNo","AskYesNoDestroy",{title:this.api.lang.getText("QUESTION"),text:this.api.lang.getText("DO_U_DESTROY",[nQuantity,oItem.name]),params:{item:oItem,quantity:nQuantity}});
      _loc4_.addEventListener("yes",this);
   }
   function hideItemViewer(bHide)
   {
      this._itvItemViewer._visible = !bHide;
      this._mcItvDescBg._visible = !bHide;
      this._mcItvIconBg._visible = !bHide;
   }
   function hideItemSetViewer(bHide)
   {
      if(bHide)
      {
         this._isvItemSetViewer.removeMovieClip();
      }
      else if(this._isvItemSetViewer == undefined)
      {
         this.attachMovie("ItemSetViewer","_isvItemSetViewer",this.getNextHighestDepth(),{_x:this._mcItemSetViewerPlacer._x,_y:this._mcItemSetViewerPlacer._y});
      }
   }
   function kamaChanged(oEvent)
   {
      this._lblKama.text = new ank.utils.ExtendedString(oEvent.value).addMiddleChar(this.api.lang.getConfigText("THOUSAND_SEPARATOR"),3);
   }
   function click(oEvent)
   {
      if(oEvent.target == this._btnClose)
      {
         this.callClose();
         return undefined;
      }
      if(this._mcArrowAnimation._visible)
      {
         this._mcArrowAnimation._visible = false;
      }
      if(oEvent.target != this._btnSelectedFilterButton)
      {
         this.api.sounds.events.onInventoryFilterButtonClick();
         this._btnSelectedFilterButton.selected = false;
         this._btnSelectedFilterButton = oEvent.target;
         this._bCeremonialFilter = false;
         this._bRunesFilter = false;
         this.showCustomSet(oEvent.target == this._btnFilterCustomSet);
         switch(oEvent.target._name)
         {
            case "_btnFilterCustomSet":
               this._aSelectedSuperTypes = [];
               this._lblFilter.text = this.api.lang.getText("CUSTOM_SET");
               this.api.datacenter.Basics.inventory_filter = "customset";
               break;
            case "_btnFilterRunes":
               this._aSelectedSuperTypes = [];
               this._bRunesFilter = true;
               this._lblFilter.text = RUNES_FILTER_TEXT;
               this.api.datacenter.Basics.inventory_filter = "runes";
               break;
            case "_btnFilterCeremonial":
               this._aSelectedSuperTypes = [];
               this._bCeremonialFilter = true;
               this._lblFilter.text = CEREMONIAL_FILTER_TEXT;
               this.api.datacenter.Basics.inventory_filter = "ceremonial";
               break;
            case "_btnFilterEquipement":
               this._aSelectedSuperTypes = FILTER_EQUIPEMENT;
               this._lblFilter.text = this.api.lang.getText("EQUIPEMENT");
               this.api.datacenter.Basics.inventory_filter = "equipement";
               break;
            case "_btnFilterNonEquipement":
               this._aSelectedSuperTypes = FILTER_NONEQUIPEMENT;
               this._lblFilter.text = this.api.lang.getText("NONEQUIPEMENT");
               this.api.datacenter.Basics.inventory_filter = "nonequipement";
               break;
            case "_btnFilterRessoureces":
               this._aSelectedSuperTypes = FILTER_RESSOURECES;
               this._lblFilter.text = this.api.lang.getText("RESSOURECES");
               this.api.datacenter.Basics.inventory_filter = "resources";
               break;
            case "_btnFilterQuest":
               this._aSelectedSuperTypes = FILTER_QUEST;
               this._lblFilter.text = this.api.lang.getText("QUEST_OBJECTS");
               this.api.datacenter.Basics.inventory_filter = "quest";
         }
         this.updateData(true);
      }
      else
      {
         oEvent.target.selected = true;
      }
   }
   function modelChanged(oEvent)
   {
      switch(oEvent.eventName)
      {
         case "updateOne":
         case "updateAll":
      }
      this.updateData(false);
      this.hideItemViewer(true);
      this.hideItemSetViewer(true);
      this.showLivingItems(false);
   }
   function onMouseUp()
   {
      this.addToQueue({object:this,method:this.enabledFromSuperType});
   }
   function dragItem(oEvent)
   {
      this.gapi.removeCursor();
      if(!this.canMoveItem())
      {
         return undefined;
      }
      if(oEvent.target.contentData == undefined)
      {
         return undefined;
      }
      if(oEvent.target.contentData.isCursed)
      {
         return undefined;
      }
      this.enabledFromSuperType(oEvent.target.contentData);
      this.gapi.setCursor(oEvent.target.contentData);
   }
   function dropItem(oEvent)
   {
      var oShortcut = this.gapi.getCursor();
      if(oShortcut.isShortcut)
      {
         // Un raccourci lâché dans l'inventaire quitte la barre, comme dans Dofus Retro
         this.gapi.removeCursor();
         this.api.network.Items.removeShortcut(oShortcut.position);
         return undefined;
      }
      if(!this.canMoveItem())
      {
         return undefined;
      }
      var _loc3_ = this.gapi.getCursor();
      if(_loc3_ == undefined)
      {
         return undefined;
      }
      var _loc4_;
      if(oEvent.target._parent == this)
      {
         _loc4_ = Number(oEvent.target._name.substr(4));
      }
      else
      {
         if(_loc3_.position == -1)
         {
            this.resetTwoHandClip();
            return undefined;
         }
         _loc4_ = -1;
      }
      if(_loc3_.position == _loc4_)
      {
         this.resetTwoHandClip();
         return undefined;
      }
      this.gapi.removeCursor();
      var _loc5_;
      if(_loc3_.Quantity > 1 && (_loc4_ == -1 || _loc4_ == 16))
      {
         _loc5_ = this.gapi.loadUIComponent("PopupQuantity","PopupQuantity",{value:_loc3_.Quantity,max:_loc3_.Quantity,params:{type:"move",position:_loc4_,item:_loc3_}});
         _loc5_.addEventListener("validate",this);
      }
      else
      {
         this.api.network.Items.movement(_loc3_.ID,_loc4_);
      }
   }
   function selectItem(oEvent)
   {
      if(Key.isDown(dofus.Constants.CHAT_INSERT_ITEM_KEY) && oEvent.target.contentData != undefined)
      {
         this.api.kernel.GameManager.insertItemInChat(oEvent.target.contentData);
      }
      else
      {
         this.showItemInfos(oEvent.target.contentData);
         this.showLivingItems(oEvent.target.contentData.skineable == true);
         if(oEvent.target.contentData.skineable)
         {
            this._livItemViewer.itemData = oEvent.target.contentData;
         }
      }
   }
   function overItem(oEvent)
   {
      this.gapi.showTooltip(oEvent.target.contentData.name,oEvent.target,-20,undefined,oEvent.target.contentData.style + "ToolTip");
   }
   function outItem(oEvent)
   {
      this.gapi.hideTooltip();
   }
   function dblClickItem(oEvent)
   {
      if(!this.canMoveItem())
      {
         return undefined;
      }
      var _loc3_ = oEvent.target.contentData;
      if(_loc3_ == undefined)
      {
         return undefined;
      }
      if(_loc3_.position == -1)
      {
         if(_loc3_.canUse && this.api.datacenter.Player.canUseObject)
         {
            this.api.network.Items.use(_loc3_.ID);
         }
         else if(this.api.lang.getConfigText("DOUBLE_CLICK_TO_EQUIP"))
         {
            this.equipItem(_loc3_);
         }
      }
      else
      {
         this.api.network.Items.movement(_loc3_.ID,-1);
      }
   }
   function getFreeSlot(oItem)
   {
      var _loc3_ = oItem.superType;
      for(var i in CONTAINER_BY_TYPE["type" + _loc3_])
      {
         if(CONTAINER_BY_TYPE["type" + _loc3_][i] != "_ctr16")
         {
            if(this[CONTAINER_BY_TYPE["type" + _loc3_][i]].contentData == undefined)
            {
               return this[CONTAINER_BY_TYPE["type" + _loc3_][i]];
            }
         }
      }
      return undefined;
   }
   function equipItem(oItem)
   {
      if(oItem.position != -1)
      {
         return undefined;
      }
      var _loc3_ = oItem.superType;
      var _loc4_ = 0;
      while(_loc4_ < SUPERTYPE_NOT_EQUIPABLE.length)
      {
         if(SUPERTYPE_NOT_EQUIPABLE[_loc4_] == _loc3_)
         {
            return undefined;
         }
         _loc4_ = _loc4_ + 1;
      }
      var _loc5_ = this.getFreeSlot(oItem);
      var _loc6_;
      var _loc8_;
      var _loc9_;
      var _loc10_;
      var _loc7_;
      if(_loc5_ != undefined)
      {
         _loc6_ = Number(_loc5_._name.substr(4));
         this.cleanRideIfNecessary(_loc3_);
         this.api.network.Items.movement(oItem.ID,_loc6_);
      }
      else
      {
         _loc8_ = this.api.lang.getSlotsFromSuperType(oItem.superType);
         _loc9_ = getTimer();
         _loc10_ = 0;
         while(_loc10_ < _loc8_.length)
         {
            if(this.api.kernel.GameManager.getLastModified(_loc8_[_loc10_]) < _loc9_)
            {
               _loc9_ = this.api.kernel.GameManager.getLastModified(_loc8_[_loc10_]);
               _loc7_ = _loc8_[_loc10_];
            }
            _loc10_ = _loc10_ + 1;
         }
         if(this["_ctr" + _loc7_].contentData.ID == undefined || _global.isNaN(this["_ctr" + _loc7_].contentData.ID))
         {
            return undefined;
         }
         if(_loc7_ == undefined || _global.isNaN(_loc7_))
         {
            return undefined;
         }
         this.cleanRideIfNecessary(_loc3_);
         this.api.network.Items.movement(this["_ctr" + _loc7_].contentData.ID,-1);
         this.api.network.Items.movement(oItem.ID,_loc7_);
      }
   }
   function cleanRideIfNecessary(nSuperType)
   {
      if(nSuperType == 12 && (!this.api.datacenter.Game.isFight && this.api.datacenter.Player.isRiding))
      {
         this.api.network.Mount.ride();
      }
   }
   function dropDownItem()
   {
      if(this.gapi.getCursor().isShortcut)
      {
         return undefined;
      }
      if(!this.canMoveItem())
      {
         return undefined;
      }
      var _loc2_ = this.gapi.getCursor();
      if(!_loc2_.canDrop)
      {
         this.gapi.loadUIComponent("AskOk","AskOkCantDrop",{title:this.api.lang.getText("IMPOSSIBLE"),text:this.api.lang.getText("CANT_DROP_ITEM")});
         return undefined;
      }
      var _loc3_;
      if(_loc2_.Quantity > 1)
      {
         _loc3_ = this.gapi.loadUIComponent("PopupQuantity","PopupQuantity",{value:1,max:_loc2_.Quantity,params:{type:"drop",item:_loc2_}});
         _loc3_.addEventListener("validate",this);
      }
      else if(this.api.kernel.OptionsManager.getOption("ConfirmDropItem"))
      {
         this.api.kernel.showMessage(undefined,this.api.lang.getText("CONFIRM_DROP_ITEM"),"CAUTION_YESNO",{name:"ConfirmDropOne",params:{item:_loc2_},listener:this});
      }
      else
      {
         this.api.network.Items.drop(_loc2_.ID,1);
      }
   }
   function validate(oEvent)
   {
      var _loc3_;
      switch(oEvent.params.type)
      {
         case "destroy":
            if(oEvent.value > 0 && !_global.isNaN(Number(oEvent.value)))
            {
               _loc3_ = Math.min(oEvent.value,oEvent.params.item.Quantity);
               this.askDestroy(oEvent.params.item,_loc3_);
            }
            break;
         case "drop":
            this.gapi.removeCursor();
            if(oEvent.value > 0 && !_global.isNaN(Number(oEvent.value)))
            {
               if(this.api.kernel.OptionsManager.getOption("ConfirmDropItem"))
               {
                  this.api.kernel.showMessage(undefined,this.api.lang.getText("CONFIRM_DROP_ITEM"),"CAUTION_YESNO",{name:"ConfirmDrop",params:{item:oEvent.params.item,minValue:oEvent.value},listener:this});
               }
               else
               {
                  this.api.network.Items.drop(oEvent.params.item.ID,Math.min(oEvent.value,oEvent.params.item.Quantity));
               }
            }
            break;
         case "move":
            if(oEvent.value > 0 && !_global.isNaN(Number(oEvent.value)))
            {
               this.api.network.Items.movement(oEvent.params.item.ID,oEvent.params.position,Math.min(oEvent.value,oEvent.params.item.Quantity));
            }
         default:
            return;
      }
   }
   function useItem(oEvent)
   {
      if(!oEvent.item.canUse || !this.api.datacenter.Player.canUseObject)
      {
         return undefined;
      }
      this.api.network.Items.use(oEvent.item.ID);
   }
   function destroyItem(oEvent)
   {
      var _loc3_;
      if(oEvent.item.Quantity > 1)
      {
         _loc3_ = this.gapi.loadUIComponent("PopupQuantity","PopupQuantity",{value:1,max:oEvent.item.Quantity,params:{type:"destroy",item:oEvent.item}});
         _loc3_.addEventListener("validate",this);
      }
      else
      {
         this.askDestroy(oEvent.item,1);
      }
   }
   function targetItem(oEvent)
   {
      if(!oEvent.item.canTarget || !this.api.datacenter.Player.canUseObject)
      {
         return undefined;
      }
      this.api.kernel.GameManager.switchToItemTarget(oEvent.item);
      this.callClose();
   }
   function yes(oEvent)
   {
      switch(oEvent.target._name)
      {
         case "AskYesNoConfirmDropOne":
            this.api.network.Items.drop(oEvent.target.params.item.ID,1);
            return;
         case "AskYesNoConfirmDrop":
            this.api.network.Items.drop(oEvent.params.item.ID,Math.min(oEvent.params.minValue,oEvent.params.item.Quantity));
            return;
         default:
            this.api.network.Items.destroy(oEvent.target.params.item.ID,oEvent.target.params.quantity);
            return;
      }
   }
   function itemSelected(oEvent)
   {
      var _loc0_;
      if((_loc0_ = oEvent.target._name) === "_cbTypes")
      {
         this._nSelectedTypeID = this._cbTypes.selectedItem.id;
         this.api.datacenter.Basics[CLASS_NAME + "_subfilter_" + this._btnSelectedFilterButton._name] = this._nSelectedTypeID;
         this.updateData();
      }
   }
   function mountChanged(oEvent)
   {
      var _loc3_ = this.api.datacenter.Player.mount;
      if(_loc3_ != undefined)
      {
         this._ctrMount.contentPath = "UI_InventoryMountIcon";
         this._mcMountCross._visible = false;
      }
      else
      {
         this._ctrMount.contentPath = "";
         this._mcMountCross._visible = true;
      }
      this.hideEpisodicContent();
   }
   function over(oEvent)
   {
      switch(oEvent.target)
      {
         case this._btnFilterEquipement:
            this.api.ui.showTooltip(this.api.lang.getText("EQUIPEMENT"),oEvent.target,-20);
            return;
         case this._btnFilterNonEquipement:
            this.api.ui.showTooltip(this.api.lang.getText("NONEQUIPEMENT"),oEvent.target,-20);
            return;
         case this._btnFilterRessoureces:
            this.api.ui.showTooltip(this.api.lang.getText("RESSOURECES"),oEvent.target,-20);
            return;
         case this._btnFilterQuest:
            this.api.ui.showTooltip(this.api.lang.getText("QUEST_OBJECTS"),oEvent.target,-20);
            return;
         case this._btnFilterCeremonial:
            this.api.ui.showTooltip(CEREMONIAL_FILTER_TEXT,oEvent.target,-20);
            return;
         case this._btnFilterRunes:
            this.api.ui.showTooltip(RUNES_FILTER_TEXT,oEvent.target,-20);
            return;
         default:
            this.api.ui.showTooltip(oEvent.target.toolTipText,oEvent.target,-20);
            return;
      }
   }
   function out(oEvent)
   {
      this.api.ui.hideTooltip();
   }
}
