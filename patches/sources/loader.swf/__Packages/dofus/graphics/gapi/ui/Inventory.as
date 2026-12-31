class dofus.graphics.gapi.ui.Inventory extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _btnClose;
   var _btnFilterEquipement;
   var _btnFilterNonEquipement;
   var _btnFilterQuest;
   var _btnFilterRessoureces;
   var _btnFilterCeremonial;
   var _btnFilterRunes;
   var _btnFilterSoul;
   var _btnFilterFavorites;
   var _isSearch;
   var _sFilter;
   var _btnFilterCustomSet;
   var _btnBank;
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
   var _lblOgrines;
   var _ldrOgrine;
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
   var _emvMount;
   var _winMount;
   var _winPreview;
   var addToQueue;
   var api;
   var attachMovie;
   var gapi;
   var getNextHighestDepth;
   var getStyle;
   var unloadThis;
   static var CLASS_NAME = "Inventory";
   static var MOUNT_WINDOW_SIZE = {width:222,height:145};
   static var MOUNT_VIEWER_OFFSET = {x:13,y:32};
   static var MOUNT_EXCHANGE_TYPE = 15;
   static var CONTAINER_BY_TYPE = {type1:["_ctr0"],type2:["_ctr1"],type3:["_ctr2","_ctr4"],type4:["_ctr3"],type5:["_ctr5"],type6:["_ctrMount"],type8:["_ctr1"],type9:["_ctr8","_ctrMount"],type10:["_ctr6"],type11:["_ctr7"],type12:["_ctr8","_ctr16"],type13:["_ctr9","_ctr10","_ctr11","_ctr12","_ctr13","_ctr14"],type7:["_ctr15"]};
   static var SUPERTYPE_NOT_EQUIPABLE = [9,14,15,16,17,18,6,19,21,20,8,22];
   // Filtres repris du client Dofus Retro 1.50.2 (EMU129-64, 65, 81, 135) : bouton de chacun et nom du filtre
   static var FILTER_BY_BUTTON = {_btnFilterEquipement:"equipement",_btnFilterNonEquipement:"nonequipement",_btnFilterRessoureces:"resources",_btnFilterFavorites:"favorites",_btnFilterQuest:"quest",_btnFilterSoul:"soul",_btnFilterRunes:"runes",_btnFilterCeremonial:"ceremonial"};
   static var DEFAULT_FILTER = "equipement";
   // Positions des boutons de filtre dans l'UI_Inventory du Retro (rangée 1, puis rangée 2).
   static var RETRO_FILTER_ROW1_Y = 76;
   static var RETRO_FILTER_ROW2_Y = 95.8;
   // Panneau « Équipement rapide » (EMU129-60), à la place de la grille
   static var CUSTOM_SET_X = 580.9;
   static var CUSTOM_SET_Y = 145;
   // Ogrines du compte, juste au-dessus des kamas, à l'écart des emplacements (EMU129-435)
   static var OGRINE_ICON = {x:330,y:167,size:16};
   static var OGRINE_LABEL = {x:308,y:180.4,width:60,height:20};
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
   // Monture équipée, à la place de l'aperçu du personnage (Dofus Retro, EMU129-145)
   function showEquippedMount(bShow)
   {
      if(this._emvMount == undefined)
      {
         if(!bShow)
         {
            return undefined;
         }
         this.attachMovie("Window","_winMount",this.getNextHighestDepth(),{_x:this._winPreview._x,_y:this._winPreview._y,styleName:"LightBrownWindow",interceptMouseEvent:true,centerScreen:false});
         this._winMount.setSize(MOUNT_WINDOW_SIZE.width,MOUNT_WINDOW_SIZE.height);
         this._winMount.title = this.api.lang.getText("MANAGE_MOUNT");
         this.attachMovie("EquippedMountViewer","_emvMount",this.getNextHighestDepth(),{_x:this._winPreview._x + MOUNT_VIEWER_OFFSET.x,_y:this._winPreview._y + MOUNT_VIEWER_OFFSET.y,styleName:"BrownLeftSmallLabel"});
      }
      this._winMount._visible = bShow;
      this._emvMount._visible = bShow;
      if(bShow)
      {
         this._emvMount.mount = this.api.datacenter.Player.mount;
         this.showLivingItems(false);
         this.showCharacterPreview(true);
         this._winPreview._visible = false;
         this._svCharacterViewer._visible = false;
      }
      else
      {
         this.showCharacterPreview(this.api.kernel.OptionsManager.getOption("CharacterPreview"));
      }
   }
   // Clic droit sur la monture équipée
   function createMountPopupMenu(oMount)
   {
      var pmMenu = this.api.ui.createPopupMenu();
      pmMenu.addStaticItem(oMount.name);
      pmMenu.addItem(this.api.lang.getText("MOUNT_INVENTORY_ACCES"),this.api.network.Exchange,this.api.network.Exchange.request,[MOUNT_EXCHANGE_TYPE]);
      pmMenu.show(_root._xmouse,_root._ymouse);
   }
   function isMount(mcContainer)
   {
      return mcContainer.contentData instanceof dofus.datacenter.Mount;
   }
   function onContentLoaded(oEvent)
   {
      this.api.datacenter.Player.mount.paint(oEvent.content);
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
      this.createOgrines();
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
      this.api.network.Exchange.askOgrines();
   }
   function createOgrines()
   {
      this.attachMovie("Loader","_ldrOgrine",this.getNextHighestDepth(),{_x:OGRINE_ICON.x,_y:OGRINE_ICON.y,scaleContent:true});
      this._ldrOgrine.setSize(OGRINE_ICON.size,OGRINE_ICON.size);
      this._ldrOgrine.contentPath = dofus.graphics.gapi.controls.inventory.MoneySymbol.getIcon(dofus.graphics.gapi.controls.inventory.MoneySymbol.OGRINES);
      this.attachMovie("Label","_lblOgrines",this.getNextHighestDepth(),{_x:OGRINE_LABEL.x,_y:OGRINE_LABEL.y,styleName:"KamaLabel"});
      this._lblOgrines.setSize(OGRINE_LABEL.width,OGRINE_LABEL.height);
   }
   function createExtraFilters()
   {
      // Disposition du Retro : rangée 1 = Équipement, Divers, Ressources, Favoris, Quête ; rangée 2 = Âmes, Runes,
      // (Cartes), Apparats, Ensembles. Le jeu de cartes du Retro n'existe pas ici : sa place va à la banque des VIP.
      this.placeFilterButton(this._btnFilterEquipement,597,RETRO_FILTER_ROW1_Y);
      this.placeFilterButton(this._btnFilterNonEquipement,619,RETRO_FILTER_ROW1_Y);
      this.placeFilterButton(this._btnFilterRessoureces,641,RETRO_FILTER_ROW1_Y);
      this.placeFilterButton(this._btnFilterQuest,685,RETRO_FILTER_ROW1_Y);
      this._lblFilter._y = 55.5;
      this.createFilterButton("_btnFilterFavorites",663,RETRO_FILTER_ROW1_Y,"FilterIcon12");
      this.createFilterButton("_btnFilterSoul",597,RETRO_FILTER_ROW2_Y,"FilterIcon8");
      this.createFilterButton("_btnFilterRunes",619,RETRO_FILTER_ROW2_Y,"FilterIcon10");
      this.createFilterButton("_btnFilterCeremonial",663,RETRO_FILTER_ROW2_Y,"FilterIcon11");
      this.createFilterButton("_btnFilterCustomSet",685,RETRO_FILTER_ROW2_Y,"UI_InventoryCustomSetIcon");
      this.createFilterButton("_btnBank",641,RETRO_FILTER_ROW2_Y,"UI_InventoryBankIcon");
      dofus.utils.VipPerk.show(this.api,this._btnBank);
      this._isSearch = new dofus.graphics.gapi.controls.inventory.ItemSearch(this,this.api,this._cbTypes,583,116.6,108);
   }
   function placeFilterButton(btn, nX, nY)
   {
      btn._x = nX;
      btn._y = nY;
   }
   function createFilterButton(sName, nX, nY, sIcon)
   {
      dofus.graphics.gapi.controls.inventory.FilterButton.create(this,sName,nX,nY,sIcon);
   }
   function get customSet()
   {
      return this._csCustomSet;
   }
   function showCustomSet(bShow)
   {
      this._cgGrid._visible = !bShow;
      this._isSearch.setVisible(!bShow);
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
      return dofus.graphics.gapi.controls.inventory.ItemFilter.accepts(this._sFilter,oItem) && this._isSearch.accepts(oItem);
   }
   function getFilterLabel()
   {
      return this._sFilter == undefined ? this.api.lang.getText("CUSTOM_SET") : dofus.graphics.gapi.controls.inventory.ItemFilter.getLabel(this.api,this._sFilter);
   }
   function refreshSearch()
   {
      this.updateData(true);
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
      for(var sButton in FILTER_BY_BUTTON)
      {
         this.listenToButton(this[sButton]);
      }
      this.listenToButton(this._btnFilterCustomSet);
      this.listenToButton(this._btnBank);
      this._isSearch.addListeners();
      this._btnClose.addEventListener("click",this);
      this._itvItemViewer.addEventListener("useItem",this);
      this._itvItemViewer.addEventListener("batchUseItem",this);
      this._itvItemViewer.addEventListener("destroyItem",this);
      this._itvItemViewer.addEventListener("targetItem",this);
      this._cbTypes.addEventListener("itemSelected",this);
      this._ctrMount.addEventListener("onContentLoaded",this);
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
   function listenToButton(btn)
   {
      btn.addEventListener("click",this);
      btn.addEventListener("over",this);
      btn.addEventListener("out",this);
   }
   function initTexts()
   {
      this._lblWeight.text = this.api.lang.getText("WEIGHT");
      this._winPreview.title = this.api.lang.getText("CHARACTER_PREVIEW",[this.api.datacenter.Player.Name]);
      this._winBg.title = this.api.lang.getText("INVENTORY");
      this._lblFilter.text = this.getFilterLabel();
      this._lblNoItem.text = this.api.lang.getText("SELECT_ITEM");
      this._winLivingItems.title = this.api.lang.getText("MANAGE_ITEM");
   }
   function initFilter()
   {
      var sFilter = this.api.datacenter.Basics.inventory_filter;
      if(sFilter == "customset")
      {
         this.selectFilterButton(this._btnFilterCustomSet);
         return undefined;
      }
      var btn = this._btnFilterEquipement;
      for(var sButton in FILTER_BY_BUTTON)
      {
         if(FILTER_BY_BUTTON[sButton] == sFilter)
         {
            btn = this[sButton];
         }
      }
      this.selectFilterButton(btn);
   }
   function selectFilterButton(btn)
   {
      this._btnSelectedFilterButton.selected = false;
      this._btnSelectedFilterButton = btn;
      btn.selected = true;
      // Pas de filtre pour les ensembles : leur panneau remplace la grille
      this._sFilter = FILTER_BY_BUTTON[btn._name];
      this.api.datacenter.Basics.inventory_filter = this._sFilter != undefined ? this._sFilter : "customset";
      this._isSearch.close();
      this.showCustomSet(this._sFilter == undefined);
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
      // Pendant une recherche, le type choisi auparavant ne cache rien
      this._nSelectedTypeID = _loc3_ != undefined && !this._isSearch.isOpen ? _loc3_ : 0;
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
      this._lblKama.text = this.formatMoney(oEvent.value);
      var nOgrines = this.api.datacenter.Player.ogrines;
      this._ldrOgrine._visible = nOgrines != undefined;
      this._lblOgrines.text = nOgrines != undefined ? this.formatMoney(nOgrines) : "";
   }
   function formatMoney(nAmount)
   {
      return new ank.utils.ExtendedString(nAmount).addMiddleChar(this.api.lang.getConfigText("THOUSAND_SEPARATOR"),3);
   }
   function click(oEvent)
   {
      if(oEvent.target == this._btnClose)
      {
         this.callClose();
         return undefined;
      }
      if(oEvent.target == this._btnBank)
      {
         this._btnBank.selected = false;
         this.api.network.Exchange.openBankAnywhere();
         return undefined;
      }
      if(this._mcArrowAnimation._visible)
      {
         this._mcArrowAnimation._visible = false;
      }
      if(oEvent.target != this._btnSelectedFilterButton)
      {
         this.api.sounds.events.onInventoryFilterButtonClick();
         this.selectFilterButton(oEvent.target);
         this._lblFilter.text = this.getFilterLabel();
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
      if(this._emvMount._visible)
      {
         this.showEquippedMount(false);
      }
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
      if(this.isMount(oEvent.target) || oEvent.target.contentData.isCursed)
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
      if(this.isMount(oEvent.target))
      {
         this.showEquippedMount(true);
         return undefined;
      }
      if(this._emvMount._visible)
      {
         this.showEquippedMount(false);
      }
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
      if(this.isMount(oEvent.target))
      {
         this.api.ui.showTooltip(oEvent.target.contentData.getToolTip(),oEvent.target,-20);
         return undefined;
      }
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
      if(_loc3_ == undefined || this.isMount(oEvent.target))
      {
         return undefined;
      }
      if(_loc3_.position == -1)
      {
         if(_loc3_.canUse && this.api.datacenter.Player.canUseObject)
         {
            if(Key.isDown(Key.CONTROL) || Key.isDown(Key.SHIFT))
            {
               this.batchUseItem({item:_loc3_});
            }
            else
            {
               this.api.network.Items.use(_loc3_.ID);
            }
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
         case "batchUse":
            this.api.network.Items.use(oEvent.params.item.ID,undefined,undefined,undefined,oEvent.value);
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
   // Plusieurs exemplaires d'un coup, comme dans Dofus Retro : menu de l'objet, ou double-clic avec Ctrl ou Maj
   function batchUseItem(oEvent)
   {
      var oItem = oEvent.item;
      if(!oItem.canUse || !this.api.datacenter.Player.canUseObject)
      {
         return undefined;
      }
      var uiQuantity = this.gapi.loadUIComponent("PopupQuantityWithDescription","PopupQuantity",{value:1,min:1,max:Math.min(dofus.aks.Items.MAX_BATCH_USE,oItem.Quantity),describer:this,params:{type:"batchUse",item:oItem}},{bForceLoad:true});
      uiQuantity.addEventListener("validate",this);
   }
   function describeQuantity(nQuantity, oParams)
   {
      return this.api.lang.getText("POPUP_QUANTITY_BATCH_USE_ITEM_DESCRIPTION",[nQuantity,oParams.item.name]);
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
         this._ctrMount.contentData = _loc3_;
         this._mcMountCross._visible = false;
      }
      else
      {
         this._ctrMount.contentData = undefined;
         this.showEquippedMount(false);
         this._mcMountCross._visible = true;
      }
      this.hideEpisodicContent();
   }
   function over(oEvent)
   {
      var sFilter = FILTER_BY_BUTTON[oEvent.target._name];
      var sText = sFilter == undefined ? oEvent.target.toolTipText : dofus.graphics.gapi.controls.inventory.ItemFilter.getLabel(this.api,sFilter);
      if(oEvent.target == this._btnFilterCustomSet)
      {
         sText = this.api.lang.getText("CUSTOM_SET");
      }
      else if(oEvent.target == this._btnBank)
      {
         sText = dofus.utils.VipPerk.getTooltip(this.api,"VIP_BANK");
      }
      this.api.ui.showTooltip(sText,oEvent.target,-20);
   }
   function out(oEvent)
   {
      this.api.ui.hideTooltip();
   }
}
