// Boutons ronds de la barre du bas, comme dans Dofus Retro (EMU129-134) : huit dans la barre, les autres dans la colonne
// que déplie le bouton « + ». On les échange en les glissant l'un sur l'autre ; l'ordre est gardé dans les options.
class dofus.graphics.gapi.ui.banner.BannerButtons
{
   var api;
   var _banner;
   var _btnMore;
   var _aLayout;
   var _aAvailable;
   var _mcPanel;
   var _mcDragged;
   var _btnDragged;
   var _btnReleased;
   var _btnTarget;
   var _bExpanded;
   var _bLocked;
   var _nX;
   var _nY;
   // iconX, iconY : milieu du dessin dans son icône, dont le cadre invisible est centré sur 0 (EMU129-276).
   // Numéros du Retro. Son bouton Évènement (12) est parmi ceux de la saison.
   static var BUTTONS = [{id:1,name:"_btnStatsJob",iconX:2,iconY:-2},{id:2,name:"_btnSpells",iconX:3,iconY:-5},{id:3,name:"_btnInventory",iconX:0,iconY:0},{id:4,name:"_btnQuests",iconX:3,iconY:-4.1},{id:5,name:"_btnMap",iconX:2,iconY:-2},{id:6,name:"_btnFriends",iconX:2,iconY:-3},{id:7,name:"_btnGuild",iconX:2,iconY:-2},{id:8,name:"_btnPvP",iconX:-0.2,iconY:-1.9},{id:9,name:"_btnMount",iconX:1.8,iconY:-1.8},{id:10,name:"_btnJobs",iconX:1.9,iconY:-3.5,icon:"UI_BannerJobIcon",window:"JobViewer",tooltip:"YOUR_JOBS"},{id:11,name:"_btnAchievement",iconX:1.7,iconY:-2.4,icon:"UI_BannerAchievementIcon",window:"Achievements",tooltip:"YOUR_ACHIEVEMENTS"},{id:13,name:"_btnTitle",iconX:1.4,iconY:-2.3,icon:"UI_BannerTitleIcon",window:"TitleAndOrnament",tooltip:"YOUR_TITLES"},{id:14,name:"_btnEncyclopedia",iconX:2.1,iconY:-1,icon:"UI_BannerEncyclopediaIcon",window:"Encyclopedia",tooltip:"ENCYCLOPEDIA"},{id:102,name:"_btnZaap",iconX:0,iconY:0,icon:"UI_BannerZaapIcon",tooltip:"VIP_ZAAP",vip:true}];
   // Boutons d'une saison Temporis, créés quand le serveur en envoie l'avancée (EMU129-308) ou les decks (EMU129-300)
   static var SEASON_BUTTONS = [{id:12,name:"_btnSeasonProgress",iconX:0,iconY:0,icon:"UI_BannerSeasonProgressIcon",window:"SeasonProgress",tooltip:"TEMPORIS_PROGRESS",manager:"SeasonProgress"},{id:101,name:"_btnSpellsCollection",iconX:0,iconY:0,icon:"UI_BannerSpellsCollectionIcon",window:"SpellsCollection",tooltip:"TR2_SPELLS_COLLECTION",manager:"SpellDecks"}];
   static var BUTTONS_IN_BAR = 8;
   static var BUTTON_SIZE = 24;
   static var BUTTON_MARGIN = 5;
   // Case de la colonne dépliée, bords compris : de x=-1 à x=34.85, dont le masque montre la partie de y=0 à y=29.5
   static var CELL_CENTER = 16.9;
   static var CELL_HEIGHT = 29;
   static var CELL_MASK_HEIGHT = 29.5;
   // Le haut arrondi couvre le début de la première case, dont les bords droits dépasseraient des coins (EMU129-276)
   static var PANEL_END_Y = -2.5;
   static var PANEL_END_BOTTOM = 8.5;
   static var PANEL_BOTTOM_MARGIN = 7.4;
   static var DRAGGED_SIZE = 32;
   function BannerButtons(oBanner)
   {
      this._banner = oBanner;
      this.api = oBanner.api;
      this._nX = oBanner._btnStatsJob._x;
      this._nY = oBanner._btnStatsJob._y;
      this._mcPanel = oBanner.createEmptyMovieClip("_mcMoreButtons",oBanner.getNextHighestDepth());
      this.createButtons();
      this.api.datacenter.Player.addEventListener("huntMatchmakingStatusChanged",this);
      this.huntMatchmakingStatusChanged({status:this.api.datacenter.Player.huntMatchmakingStatus});
      this.reload();
      Mouse.addListener(this);
   }
   function createButtons()
   {
      this._aAvailable = new Array();
      var i = 0;
      while(i < BUTTONS.length)
      {
         this.addButton(BUTTONS[i]);
         i = i + 1;
      }
      this.addSeasonButtons();
      this._btnMore = this._banner._btnMore = this.createButton("_btnMore","UI_BannerMoreIcon");
      this._btnMore._x = this._nX + BUTTONS_IN_BAR * (BUTTON_SIZE + BUTTON_MARGIN);
      this._btnMore._y = this._nY;
      this._btnMore.addEventListener("click",this);
   }
   function addButton(oButton)
   {
      var btn = this._banner[oButton.name];
      if(btn == undefined)
      {
         btn = this.createButton(oButton.name,oButton.icon);
         btn.addEventListener("click",this);
         btn.addEventListener("over",this);
         btn.addEventListener("out",this);
         if(oButton.vip)
         {
            dofus.utils.VipPerk.show(this.api,btn);
         }
      }
      else
      {
         // Au-dessus de la colonne, où ce bouton peut se retrouver
         btn.swapDepths(this._banner.getNextHighestDepth());
      }
      if(btn._visible)
      {
         this._aAvailable.push(oButton);
         this.makeDraggable(btn);
      }
   }
   // Vrai si un bouton manquait
   function addSeasonButtons()
   {
      var bAdded = false;
      var i = 0;
      while(i < SEASON_BUTTONS.length)
      {
         var oButton = SEASON_BUTTONS[i];
         if(this.api.datacenter.Player[oButton.manager].isOpen && this._banner[oButton.name] == undefined)
         {
            this.addButton(oButton);
            bAdded = true;
         }
         i = i + 1;
      }
      return bAdded;
   }
   // Le serveur a montré la saison après la création de la barre
   function showSeasonButtons()
   {
      if(this.addSeasonButtons())
      {
         this.reload();
      }
   }
   // Le bouton de conquête change de fond pendant une recherche de traque, puis clignote une fois la cible trouvée (EMU129-146)
   function huntMatchmakingStatusChanged(oEvent)
   {
      var sState = "";
      if(oEvent.status.isActive)
      {
         sState = !oEvent.status.isTargetFound ? "InSearch" : "WaitResponse";
      }
      this._banner._btnPvP.backgroundDown = "ButtonBannerRound" + sState + "Down";
      this._banner._btnPvP.backgroundUp = "ButtonBannerRound" + sState + "Up";
   }
   function getPvPTooltip()
   {
      var sTooltip = this.api.lang.getText("CONQUEST_WORD") + " " + this.api.lang.getText("AND") + " " + this.api.lang.getText("HUNT");
      if(this.api.datacenter.Player.huntMatchmakingStatus.isTargetFound)
      {
         sTooltip += "\n\n" + this.api.lang.getText("HUNT_LOOKING_FOR_TARGET_HURRY_UP_ALIGN_" + this.api.datacenter.Player.alignment.index);
      }
      return sTooltip;
   }
   function createButton(sName, sIcon)
   {
      var btnModel = this._banner._btnStatsJob;
      var btn = this._banner.attachMovie("Button",sName,this._banner.getNextHighestDepth(),{_xscale:btnModel._xscale,_yscale:btnModel._yscale,backgroundDown:"ButtonBannerRoundDown",backgroundUp:"ButtonBannerRoundUp",icon:sIcon,styleName:"none"});
      btn.setSize(btnModel.width,btnModel.height);
      return btn;
   }
   function reload()
   {
      this._bLocked = this.api.kernel.OptionsManager.getOption("BannerLayoutLocked") == true;
      this._aLayout = this.readLayout(this.api.kernel.OptionsManager.getOption("BannerLayout"));
      this.showMoreButtons(false);
   }
   // Ordre enregistré (numéros séparés par des virgules), suivi des boutons qu'il ne connaît pas encore
   function readLayout(sLayout)
   {
      var aLeft = this._aAvailable.slice();
      var aLayout = new Array();
      var aIds = String(sLayout).split(",");
      var i = 0;
      while(i < aIds.length)
      {
         var j = 0;
         while(j < aLeft.length)
         {
            if(aLeft[j].id == Number(aIds[i]))
            {
               aLayout.push(aLeft[j]);
               aLeft.splice(j,1);
               break;
            }
            j = j + 1;
         }
         i = i + 1;
      }
      return aLayout.concat(aLeft);
   }
   function saveLayout()
   {
      var aIds = new Array();
      var i = 0;
      while(i < this._aLayout.length)
      {
         aIds.push(this._aLayout[i].id);
         i = i + 1;
      }
      this.api.kernel.OptionsManager.setOption("BannerLayout",aIds.join(","));
   }
   function set locked(bLocked)
   {
      this._bLocked = bLocked;
   }
   function get locked()
   {
      return this._bLocked;
   }
   function get expanded()
   {
      return this._bExpanded;
   }
   function showMoreButtons(bShow)
   {
      this._bExpanded = bShow;
      this._btnMore.icon = !bShow ? "UI_BannerMoreIcon" : "UI_BannerLessIcon";
      this.placeButtons();
   }
   function setCovered(bCovered)
   {
      // Le panneau de droite (fiche du combattant survolé) passe devant les icônes : elles s'effacent (EMU129-137)
      if(!bCovered)
      {
         this.placeButtons();
         return undefined;
      }
      var i = 0;
      while(i < BUTTONS_IN_BAR && i < this._aLayout.length)
      {
         this._banner[this._aLayout[i].name]._visible = false;
         i = i + 1;
      }
      this._btnMore._visible = false;
   }
   function placeButtons()
   {
      for(var sClip in this._mcPanel)
      {
         this._mcPanel[sClip].removeMovieClip();
      }
      var nMoreX = this._btnMore._x;
      var nY = this._nY - PANEL_BOTTOM_MARGIN;
      var nCellX = nMoreX + BUTTON_SIZE / 2 - CELL_CENTER;
      var mcCell;
      var i = 0;
      while(i < this._aLayout.length)
      {
         var btn = this._banner[this._aLayout[i].name];
         if(i < BUTTONS_IN_BAR)
         {
            btn._x = this._nX + i * (BUTTON_SIZE + BUTTON_MARGIN);
            btn._y = this._nY;
            btn._visible = true;
            // Dans la barre, l'icône garde sa place d'origine
            btn.icon = btn.icon;
         }
         else
         {
            nY -= CELL_HEIGHT;
            btn._x = nMoreX;
            btn._y = nY + (CELL_HEIGHT - BUTTON_SIZE) / 2;
            btn._visible = this._bExpanded;
            btn.iconClip._x = BUTTON_SIZE / 2 - this._aLayout[i].iconX;
            btn.iconClip._y = BUTTON_SIZE / 2 - this._aLayout[i].iconY;
            if(this._bExpanded)
            {
               mcCell = this._mcPanel.attachMovie("MoreButtonBackground","_mcCell" + i,i);
               mcCell._x = nCellX;
               mcCell._y = nY;
            }
         }
         i = i + 1;
      }
      this._btnMore._visible = this._aLayout.length > BUTTONS_IN_BAR;
      if(this._bExpanded)
      {
         mcCell._mcMask._y = PANEL_END_BOTTOM;
         mcCell._mcMask._height = CELL_MASK_HEIGHT - PANEL_END_BOTTOM;
         mcCell = this._mcPanel.attachMovie("MoreButtonBannerEnd","_mcEnd",i);
         mcCell._x = nCellX;
         mcCell._y = nY + PANEL_END_Y;
      }
   }
   // Le bouton garde ses gestes ; s'y ajoute le départ de la souris, bouton enfoncé
   function makeDraggable(btn)
   {
      var oGestures = ank.gapi.controls.Button.prototype;
      var ref = this;
      btn.onPress = function()
      {
         ref._btnReleased = undefined;
         oGestures.onPress.call(this);
      };
      btn.onRelease = function()
      {
         if(ref._btnDragged == this || ref._btnReleased == this)
         {
            // Revenu à son point de départ : ce n'est pas un clic
            this.selected = false;
            return undefined;
         }
         oGestures.onRelease.call(this);
      };
      btn.onDragOut = function()
      {
         if(!ref._bLocked && ref._btnDragged == undefined)
         {
            ref.startDrag(this);
         }
      };
   }
   function startDrag(btn)
   {
      this.api.ui.hideTooltip();
      this._btnDragged = btn;
      btn.selected = false;
      this._mcDragged = this._banner.createEmptyMovieClip("_mcDraggedButton",this._banner.getNextHighestDepth());
      var mcIcon = this._mcDragged.attachMovie(btn.icon,"_mcIcon",1);
      var nScale = DRAGGED_SIZE / Math.max(mcIcon._width,mcIcon._height) * 100;
      mcIcon._xscale = mcIcon._yscale = nScale;
      var oBounds = mcIcon.getBounds(this._mcDragged);
      mcIcon._x -= (oBounds.xMin + oBounds.xMax) / 2;
      mcIcon._y -= (oBounds.yMin + oBounds.yMax) / 2;
      this.followMouse();
   }
   function followMouse()
   {
      this._mcDragged._x = this._banner._xmouse;
      this._mcDragged._y = this._banner._ymouse;
      var btn = this.getButtonUnderMouse();
      if(btn != this._btnTarget)
      {
         this._btnTarget._alpha = 100;
         this._btnTarget = btn;
         if(btn != this._btnDragged)
         {
            btn._alpha = 50;
         }
      }
   }
   function getButtonUnderMouse()
   {
      var i = 0;
      while(i < this._aLayout.length)
      {
         var btn = this._banner[this._aLayout[i].name];
         if(btn._visible && btn.hitTest(_root._xmouse,_root._ymouse,false))
         {
            return btn;
         }
         i = i + 1;
      }
      return undefined;
   }
   function onMouseMove()
   {
      if(this._banner._name == undefined)
      {
         Mouse.removeListener(this);
         return undefined;
      }
      if(this._btnDragged != undefined)
      {
         this.followMouse();
      }
   }
   function onMouseUp()
   {
      if(this._btnDragged == undefined)
      {
         return undefined;
      }
      this.followMouse();
      this._btnTarget._alpha = 100;
      this.swap(this._btnDragged._name,this._btnTarget._name);
      this._mcDragged.removeMovieClip();
      this._btnReleased = this._btnDragged;
      this._btnDragged = undefined;
      this._btnTarget = undefined;
   }
   function swap(sFrom, sTo)
   {
      var nFrom = this.getPosition(sFrom);
      var nTo = this.getPosition(sTo);
      if(nFrom == undefined || nTo == undefined || nFrom == nTo)
      {
         return undefined;
      }
      var oButton = this._aLayout[nFrom];
      this._aLayout[nFrom] = this._aLayout[nTo];
      this._aLayout[nTo] = oButton;
      this.placeButtons();
      this.saveLayout();
   }
   function getPosition(sName)
   {
      var i = 0;
      while(i < this._aLayout.length)
      {
         if(this._aLayout[i].name == sName)
         {
            return i;
         }
         i = i + 1;
      }
      return undefined;
   }
   function click(oEvent)
   {
      this.api.kernel.GameManager.signalFightActivity();
      if(oEvent.target == this._btnMore)
      {
         this.api.sounds.events.onBannerRoundButtonClick();
         this.showMoreButtons(!this._bExpanded);
      }
      else if(oEvent.target._name == "_btnZaap")
      {
         this.api.sounds.events.onBannerRoundButtonClick();
         this.showMoreButtons(false);
         this.api.network.Waypoints.openAnywhere();
      }
      else
      {
         var sWindow = this._aLayout[this.getPosition(oEvent.target._name)].window;
         // Dans un donjon, la fenêtre des succès s'ouvre sur ceux de ce donjon
         var oParams = sWindow != "Achievements" ? undefined : {_nShownAchievementID:this.api.lang.getDungeonAchievement(this.api.datacenter.Map.subarea,this.api.datacenter.Map.id)};
         this._banner.toggleMoreWindow(sWindow,oParams);
      }
   }
   function over(oEvent)
   {
      var oButton = this._aLayout[this.getPosition(oEvent.target._name)];
      if(oButton.tooltip != undefined && this._btnDragged == undefined)
      {
         this._banner.showButtonTooltip(oButton.vip ? dofus.utils.VipPerk.getTooltip(this.api,oButton.tooltip) : this.api.lang.getText(oButton.tooltip),oEvent.target);
      }
   }
   function out(oEvent)
   {
      this.api.ui.hideTooltip();
   }
}
