// Clic droit du jeu, comme dans Dofus Retro : une action ou un menu, selon ce qui est sous la souris (EMU129-132).
//
// L'ActionScript 2 n'a pas d'événement pour ce bouton. Selon le lecteur, le clic arrive par l'une de ces voies ou par
// les deux :
// - le menu contextuel du clip racine, vide, dont onSelect est appelé à chaque clic (lecteur Flash, Ruffle de bureau) ;
// - l'état du bouton, lu à chaque image (Ruffle dans le navigateur, où la page coupe ce menu).
// Chaque voie compte donc ses clics, et celui que l'autre a déjà compté ne sert pas une seconde fois.
class ank.gapi.controls.RightClick
{
   var api;
   var _bWasDown;
   var _bWasToggled;
   var _nMenuClicks;
   var _nReadClicks;
   var _nHandledClicks;
   // Code du bouton droit pour Key.isDown
   static var BUTTON = 2;
   function RightClick(oAPI, mcContainer)
   {
      this.api = oAPI;
      this._nMenuClicks = 0;
      this._nReadClicks = 0;
      this._nHandledClicks = 0;
      this._bWasDown = false;
      this._bWasToggled = Key.isToggled(BUTTON);
      var ref = this;
      var cmMenu = new ContextMenu(function()
      {
         ref.onMenu();
      });
      cmMenu.hideBuiltInItems();
      _root.menu = cmMenu;
      // À 60 images/s, _root est le clip où tourne le jeu (_lockroot) : là où il ne dessine rien, le lecteur s'adresse
      // à la vraie racine
      _level0.menu = cmMenu;
      mcContainer.createEmptyMovieClip("_mcRightClick",mcContainer.getNextHighestDepth()).onEnterFrame = function()
      {
         ref.readButton();
      };
   }
   function onMenu()
   {
      this._nMenuClicks = this._nMenuClicks + 1;
      this.countClick(this._nMenuClicks);
   }
   function readButton()
   {
      var bDown = Key.isDown(BUTTON);
      // isToggled change à chaque appui : un clic commencé et fini entre deux images se voit aussi
      var bToggled = Key.isToggled(BUTTON);
      if(!this._bWasDown && (bDown || bToggled != this._bWasToggled))
      {
         this._nReadClicks = this._nReadClicks + 1;
         this.countClick(this._nReadClicks);
      }
      this._bWasDown = bDown;
      this._bWasToggled = bToggled;
   }
   function countClick(nCount)
   {
      if(nCount > this._nHandledClicks)
      {
         this._nHandledClicks = nCount;
         this.onClick();
      }
   }
   function onClick()
   {
      if(this.isOverFocusedField())
      {
         // Le lecteur y propose son propre menu, copier et coller
         return undefined;
      }
      this.api.ui.hideTooltip();
      ank.gapi.controls.PopupMenu.currentPopupMenu.onMouseUp();
      if(!this.clickOnWindow() && !this.clickOnMap())
      {
         this.showGameMenu();
      }
   }
   function isOverFocusedField()
   {
      var tfFocused = eval(Selection.getFocus());
      return tfFocused.type == "input" && (tfFocused._xmouse >= 0 && (tfFocused._xmouse < tfFocused._width && (tfFocused._ymouse >= 0 && tfFocused._ymouse < tfFocused._height)));
   }
   // Objet d'une fenêtre : son menu, ou ses recettes avec Ctrl. La barre de raccourcis répond pour ses cases.
   function clickOnWindow()
   {
      var mcTarget = ank.gapi.controls.Container.getRollOver();
      var oContent = mcTarget.contentData;
      if(mcTarget == undefined)
      {
         mcTarget = ank.gapi.controls.list.SelectableRow.getRollOver();
         oContent = mcTarget.item;
      }
      var mcWindow = this.api.ui.getComponentAround(mcTarget);
      if(mcWindow == this.api.ui.getUIComponent("Encyclopedia") && mcWindow != undefined)
      {
         oContent = mcWindow.getRowContent(oContent);
      }
      if(oContent.isMonster)
      {
         dofus.graphics.gapi.ui.Encyclopedia.showMonsterMenu(oContent.id);
         return true;
      }
      if(oContent instanceof dofus.datacenter.Item)
      {
         if(Key.isDown(Key.CONTROL))
         {
            dofus.graphics.gapi.controls.itemviewer.ItemActionMenu.showRecipes(this.api,oContent);
         }
         else
         {
            dofus.graphics.gapi.controls.itemviewer.ItemActionMenu.show(this.api,oContent,this.api.ui.getComponentAround(mcTarget)._itvItemViewer);
         }
         return true;
      }
      if(oContent instanceof dofus.datacenter.Mount)
      {
         this.api.ui.getComponentAround(mcTarget).createMountPopupMenu(oContent);
         return true;
      }
      if(this.api.ui.getUIComponent("Achievements").onRightClick() == true)
      {
         return true;
      }
      if(this.api.ui.getUIComponent("SpellsCollection").onRightClick(mcTarget) == true)
      {
         return true;
      }
      if(this.api.ui.getUIComponent("MapExplorer").onRightClick() == true)
      {
         return true;
      }
      var oBanner = this.api.ui.getUIComponent("Banner");
      return oBanner.shortcuts.onRightClick(mcTarget) == true || oBanner.onRightClick() == true;
   }
   // Élément de la carte : ce que ferait Maj + clic. Un joueur n'a pas d'action directe.
   function clickOnMap()
   {
      var mcSprite = this.api.gfx.getRollOverSprite();
      if(mcSprite != undefined && !(mcSprite.data instanceof dofus.datacenter.Character))
      {
         this.api.gfx.onSpriteRelease(mcSprite,true);
         return true;
      }
      var mcObject = this.api.gfx.getRollOverObject();
      if(mcObject != undefined)
      {
         this.api.gfx.onObjectRelease(mcObject,true);
         return true;
      }
      return false;
   }
   function showGameMenu()
   {
      var oMenu;
      if(this.api.datacenter.Basics.inGame && this.api.datacenter.Player.isAuthorized)
      {
         // Maître du jeu : le panel admin, sur le joueur survolé s'il y en a un, avec le menu du client en première ligne
         var oPlayer = this.api.gfx.getRollOverSprite().data;
         oMenu = this.api.kernel.AdminManager.getAdminPopupMenu(!(oPlayer instanceof dofus.datacenter.Character) ? undefined : oPlayer.name);
         oMenu.addItem(this.getVersionText() + " >>",this,this.showClientMenu);
         oMenu.items.unshift(oMenu.items.pop());
         oMenu.show(_root._xmouse,_root._ymouse,true);
      }
      else
      {
         this.showClientMenu();
      }
   }
   function getVersionText()
   {
      return dofus.utils.ClientVersion.getGameText(false);
   }
   function showClientMenu()
   {
      var oOptions = this.api.kernel.OptionsManager;
      var bMovableBar = oOptions.getOption("MovableBar");
      var oMenu = this.api.ui.createPopupMenu();
      oMenu.addStaticItem(this.getVersionText());
      oMenu.addStaticItem(dofus.utils.ClientVersion.getPlayerText(false));
      oMenu.addItem(this.api.lang.getText("OPTION_DEFAULTQUALITY") + " >>",this,this.showQualityMenu);
      oMenu.addItem(this.api.lang.getText("OPTIONS"),this.api.ui,this.api.ui.loadUIComponent,["Options","Options",{_y:(this.api.ui.screenHeight != 432 ? 0 : -50)},{bAlwaysOnTop:true}]);
      oMenu.addItem(this.api.lang.getText("OPTION_MOVABLEBAR"),oOptions,oOptions.setOption,["MovableBar",!bMovableBar]);
      oMenu.show(_root._xmouse,_root._ymouse,true);
   }
   function showQualityMenu()
   {
      var aQualities = ["low","medium","high"];
      var oOptions = this.api.kernel.OptionsManager;
      var oMenu = this.api.ui.createPopupMenu();
      oMenu.addStaticItem(this.api.lang.getText("OPTION_DEFAULTQUALITY"));
      var i = 0;
      while(i < aQualities.length)
      {
         oMenu.addItem(this.api.lang.getText("QUALITY_" + aQualities[i].toUpperCase()),oOptions,oOptions.setOption,["DefaultQuality",aQualities[i]],oOptions.getOption("DefaultQuality") != aQualities[i]);
         i = i + 1;
      }
      oMenu.show(_root._xmouse,_root._ymouse,true);
   }
}
