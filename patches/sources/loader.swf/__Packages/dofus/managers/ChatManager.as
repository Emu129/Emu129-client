class dofus.managers.ChatManager extends dofus.utils.ApiElement
{
   var _aBlacklist;
   var _aItemsBuffer;
   var _aMessages;
   var _aMessagesBuffer;
   var _oFightMessages;
   var _nMessageCounterInfo;
   // Affichage en attente (EMU129-319)
   var _nRefreshTimer;
   var _bForceNextRefresh = false;
   var _oCensorDictionnary;
   var api;
   static var _sSelf = null;
   static var TYPE_INFOS = 0;
   static var TYPE_ERRORS = 1;
   static var TYPE_MESSAGES = 2;
   static var TYPE_WISP = 3;
   static var TYPE_GUILD = 4;
   static var TYPE_PVP = 5;
   static var TYPE_RECRUITMENT = 6;
   static var TYPE_TRADE = 7;
   static var TYPE_MEETIC = 8;
   static var TYPE_ADMIN = 9;
   static var TYPE_GAME_EVENTS = 10;
   static var TYPE_VIP = 11;
   // Réponses des commandes du client : toujours visibles, sans case (EMU129-376)
   static var TYPE_COMMANDS = 12;
   // Le dernier canal, pour les boucles sur tous les canaux
   static var LAST_TYPE = 12;
   static var COMMANDS_CHAT_COLOR = "009901";
   static var GAME_EVENTS_CHAT_COLOR = "A3005A";
   static var VIP_CHAT_COLOR = "1E3ADB";
   static var MAX_ALL_LENGTH = 150;
   static var MAX_INFOS_LENGTH = 50;
   static var MAX_VISIBLE = 30;
   static var EMPTY_ZONE_LENGTH = 31;
   static var STOP_SCROLL_LENGTH = 6;
   static var MAX_ITEM_BUFFER_LENGTH = 75;
   static var MONSTER_PREFIX = "m";
   static var ACHIEVEMENT_PREFIX = "a";
   static var MAX_POS_REPLACE = 6;
   static var ADMIN_BUFFER_MULTIPLICATOR = 5;
   // Les messages arrivés dans ce délai (en ms) sont affichés en une fois
   static var REFRESH_DELAY = 50;
   static var _bHasAdminBuffers = false;
   static var HTML_NB_PASS_MAX = 300;
   var _aVisibleTypes = [true,true,true,true,true,true,true,true,true,true,true,true,true];
   var _nItemsBufferIDs = 0;
   var _bFirstErrorCatched = false;
   var _bUseInWordCensor = false;
   static var CENSORSHIP_CHAR = ["%","&","§","@","?"];
   static var PONCTUATION = [".","!","?","~"];
   static var LINK_FILTERS = ["WWW","HTTP","@",".COM",".FR",".INFO","HOTMAIL","MSN","GMAIL","FTP"];
   static var WHITE_LIST = [".DOFUS.COM",".ANKAMA-GAMES.COM",".GOOGLE.COM",".DOFUS.FR",".DOFUS.DE",".DOFUS.ES",".DOFUS.CO.UK",".WAKFU.COM",".ANKAMA-SHOP.COM",".ANKAMA.COM",".ANKAMA-EDITIONS.COM",".ANKAMA-WEB.COM",".ANKAMA-EVENTS.COM",".DOFUS-ARENA.COM",".MUTAFUKAZ.COM",".MANGA-DOFUS.COM",".LABANDEPASSANTE.FR","@_@",".ANKAMA-PLAY.COM"];
   function ChatManager(oAPI)
   {
      super();
      _sSelf = this;
      this.initialize(oAPI);
   }
   static function getInstance()
   {
      return _sSelf;
   }
   function initialize(oAPI)
   {
      super.initialize(oAPI);
      this._aItemsBuffer = new Array();
      this._aMessagesBuffer = new Array();
      this._nItemsBufferIDs = 0;
      this._aBlacklist = new Array();
      this._oFightMessages = new dofus.managers.chat.FightMessages(oAPI);
      this.updateRigth();
      this.clear();
   }
   function get fightMessages()
   {
      return this._oFightMessages;
   }
   function updateRigth()
   {
      // Appelée à chaque entrée en jeu : sans ce test, le tchat d'un maître du jeu grandissait à chaque reconnexion
      if(this.api.datacenter.Player.isAuthorized && !_bHasAdminBuffers)
      {
         _bHasAdminBuffers = true;
         MAX_VISIBLE *= ADMIN_BUFFER_MULTIPLICATOR;
         MAX_ALL_LENGTH *= ADMIN_BUFFER_MULTIPLICATOR;
         MAX_ITEM_BUFFER_LENGTH *= ADMIN_BUFFER_MULTIPLICATOR;
      }
   }
   function clear()
   {
      this._aMessages = new Array();
      this._nMessageCounterInfo = 0;
      this.api.ui.getUIComponent("Banner").webChat.clear();
   }
   // Prêts à afficher
   function get messages()
   {
      var i = 0;
      while(i < this._aMessages.length)
      {
         checkHtml(this._aMessages[i]);
         i = i + 1;
      }
      return this._aMessages;
   }
   function setTypes(aTypes)
   {
      this._aVisibleTypes = aTypes;
      this.refresh(true);
   }
   function isTypeVisible(nType)
   {
      return this._aVisibleTypes[nType];
   }
   function setTypeVisible(nType, bVisible)
   {
      this._aVisibleTypes[nType] = bVisible;
      this.refresh(true);
   }
   function initCensorDictionnary()
   {
      var _loc2_;
      if(this._oCensorDictionnary == undefined)
      {
         this._oCensorDictionnary = new Object();
         _loc2_ = this.api.lang.getCensoredWords();
         for(var j in _loc2_)
         {
            this._oCensorDictionnary[String(_loc2_[j].c).toUpperCase()] = {weight:Number(_loc2_[j].l),id:Number(j),parseWord:_loc2_[j].d};
            if(_loc2_[j].d)
            {
               this._bUseInWordCensor = true;
            }
         }
      }
   }
   function applyOutputCensorship(sText)
   {
      if(this.api.datacenter.Player.isAuthorized)
      {
         return true;
      }
      if(!this.api.lang.getConfigText("CENSORSHIP_ENABLE_OUTPUT"))
      {
         return true;
      }
      this.initCensorDictionnary();
      var _loc3_ = -1;
      var _loc4_ = 0;
      var _loc5_ = -1;
      var _loc6_ = this.avoidPonctuation(sText.toUpperCase()).split(" ");
      for(var i in _loc6_)
      {
         if(this._oCensorDictionnary[_loc6_[i]] != undefined)
         {
            if(Number(this._oCensorDictionnary[_loc6_[i]].weight) > _loc3_)
            {
               _loc3_ = Number(this._oCensorDictionnary[_loc6_[i]].weight);
               _loc4_ = Number(this._oCensorDictionnary[_loc6_[i]].id);
            }
         }
         else if(this._bUseInWordCensor)
         {
            for(var j in this._oCensorDictionnary)
            {
               _loc5_ = _loc6_[i].indexOf(j);
               if(_loc5_ != -1 && this._oCensorDictionnary[j].parseWord)
               {
                  if(Number(this._oCensorDictionnary[j].weight) > _loc3_)
                  {
                     _loc3_ = Number(this._oCensorDictionnary[j].weight);
                     _loc4_ = Number(this._oCensorDictionnary[j].id);
                  }
               }
            }
         }
      }
      if(_loc3_ >= this.api.lang.getConfigText("SEND_CENSORSHIP_SINCE"))
      {
         this.api.network.Basics.sanctionMe(_loc3_,_loc4_);
      }
      if(_loc3_ > 0)
      {
         this.api.kernel.showMessage(undefined,this.api.lang.getText("PLEASE_RESTRAIN_TO_A_POLITE_VOCABULARY"),"ERROR_CHAT");
         return false;
      }
      return true;
   }
   function applyInputCensorship(sText)
   {
      if(!this.api.kernel.OptionsManager.getOption("CensorshipFilter") || !this.api.lang.getConfigText("CENSORSHIP_ENABLE_INPUT"))
      {
         return sText;
      }
      this.initCensorDictionnary();
      var _loc3_ = new Array();
      var _loc4_ = sText.split(" ");
      var _loc5_ = this.avoidPonctuation(sText.toUpperCase()).split(" ");
      var _loc6_ = -1;
      for(var i in _loc5_)
      {
         _loc6_ = -1;
         if(this._oCensorDictionnary[_loc5_[i]] != undefined)
         {
            _loc3_.push(this.getCensoredWord(_loc5_[i]));
            _loc6_ = 0;
         }
         else if(this._bUseInWordCensor)
         {
            for(var j in this._oCensorDictionnary)
            {
               _loc6_ = _loc5_[i].indexOf(j);
               if(_loc6_ != -1 && this._oCensorDictionnary[j].parseWord)
               {
                  _loc3_.push(this.getCensoredWord(_loc5_[i]));
                  break;
               }
               _loc6_ = -1;
            }
         }
         if(_loc6_ == -1)
         {
            _loc3_.push(_loc4_[i]);
         }
      }
      _loc3_.reverse();
      return _loc3_.join(" ");
   }
   function avoidPonctuation(sWord)
   {
      var _loc3_ = new String();
      var _loc4_ = 0;
      var _loc5_;
      while(_loc4_ < sWord.length)
      {
         _loc5_ = sWord.charCodeAt(_loc4_);
         if(_loc5_ > 47 && _loc5_ < 58 || (_loc5_ > 64 && _loc5_ < 91 || _loc5_ == 32))
         {
            _loc3_ += sWord.charAt(_loc4_);
         }
         _loc4_ = _loc4_ + 1;
      }
      return _loc3_;
   }
   function getCensoredWord(sWord)
   {
      var _loc3_ = new String();
      var _loc4_ = new String();
      var _loc5_ = 0;
      var _loc6_;
      var _loc7_;
      while(_loc5_ < sWord.length)
      {
         _loc6_ = sWord.charCodeAt(_loc5_);
         if(_loc6_ > 47 && _loc6_ < 58 || (_loc6_ > 64 && _loc6_ < 91 || _loc6_ > 96 && _loc6_ < 123))
         {
            _loc7_ = new String();
            do
            {
               _loc7_ = CENSORSHIP_CHAR[Math.floor(Math.random() * CENSORSHIP_CHAR.length)];
            }
            while(_loc7_ == _loc4_);
            _loc3_ += _loc4_ = _loc7_;
         }
         else
         {
            _loc3_ += _loc4_ = sWord.charAt(_loc5_);
         }
         _loc5_ = _loc5_ + 1;
      }
      return _loc3_;
   }
   function addLinkWarning(sText)
   {
      var _loc3_ = sText.toUpperCase();
      if(_loc3_.indexOf("</A>") > -1)
      {
         _loc3_ = _loc3_.substr(_loc3_.indexOf("</A>"));
      }
      var _loc4_ = _loc3_.split(" ");
      var _loc5_ = false;
      var _loc6_ = 0;
      var _loc7_;
      var _loc8_;
      var _loc9_;
      while(_loc6_ < _loc4_.length)
      {
         _loc7_ = false;
         _loc8_ = 0;
         while(_loc8_ < LINK_FILTERS.length)
         {
            if(_loc4_[_loc6_].indexOf(LINK_FILTERS[_loc8_]) > -1)
            {
               _loc7_ = true;
               break;
            }
            _loc8_ = _loc8_ + 1;
         }
         if(_loc7_)
         {
            _loc9_ = 0;
            while(_loc9_ < WHITE_LIST.length)
            {
               if(_loc4_[_loc6_].indexOf(WHITE_LIST[_loc9_]) > -1)
               {
                  _loc7_ = false;
                  break;
               }
               _loc9_ = _loc9_ + 1;
            }
         }
         if(_loc7_)
         {
            _loc5_ = true;
            break;
         }
         _loc6_ = _loc6_ + 1;
      }
      if(_loc5_)
      {
         sText += " [<font color=\"#006699\"><u><b><a href=\'asfunction:onHref,ShowLinkWarning,CHAT_LINK_WARNING_TEXT\'>" + this.api.lang.getText("CHAT_LINK_WARNING") + "</a></b></u></font>]";
      }
      return sText;
   }
   // Messages de la recherche de traque (Dofus Retro, EMU129-146)
   static var HUNT_CHAT_COLOR = "EB420C";
   static var HUNT_FOUND_ID = "HUNT_FOUND";
   function addText(sText, sColor, bSound, sUniqId)
   {
      if(bSound == undefined)
      {
         bSound = true;
      }
      var _loc6_ = "";
      var _loc9_ = false;
      var _loc7_;
      var _loc8_;
      switch(sColor)
      {
         case dofus.Constants.MSG_CHAT_COLOR:
            _loc7_ = TYPE_MESSAGES;
            _loc9_ = true;
            _loc8_ = true;
            break;
         case dofus.Constants.EMOTE_CHAT_COLOR:
            _loc7_ = TYPE_MESSAGES;
            _loc9_ = true;
            _loc8_ = true;
            break;
         case dofus.Constants.THINK_CHAT_COLOR:
            _loc7_ = TYPE_MESSAGES;
            _loc9_ = true;
            _loc8_ = true;
            break;
         case dofus.Constants.GROUP_CHAT_COLOR:
         case dofus.Constants.MSGCHUCHOTE_CHAT_COLOR:
            _loc7_ = TYPE_WISP;
            _loc9_ = true;
            _loc8_ = true;
            if(bSound)
            {
               this.api.sounds.events.onChatWisper();
            }
            break;
         case dofus.Constants.INFO_CHAT_COLOR:
            _loc7_ = TYPE_INFOS;
            this._nMessageCounterInfo = this._nMessageCounterInfo + 1;
            _loc8_ = false;
            break;
         case dofus.Constants.ERROR_CHAT_COLOR:
            _loc7_ = TYPE_ERRORS;
            _loc8_ = true;
            if(bSound)
            {
               if(this._bFirstErrorCatched)
               {
                  this.api.sounds.events.onError();
               }
               else
               {
                  this._bFirstErrorCatched = true;
               }
            }
            break;
         case dofus.Constants.GUILD_CHAT_COLOR:
            _loc7_ = TYPE_GUILD;
            _loc9_ = true;
            _loc8_ = true;
            if(bSound && this.api.kernel.OptionsManager.getOption("GuildMessageSound"))
            {
               this.api.sounds.events.onChatWisper();
            }
            break;
         case dofus.Constants.PVP_CHAT_COLOR:
            _loc7_ = TYPE_PVP;
            _loc9_ = true;
            _loc8_ = true;
            break;
         case dofus.Constants.TRADE_CHAT_COLOR:
            _loc7_ = TYPE_TRADE;
            _loc9_ = true;
            _loc8_ = true;
            break;
         case dofus.Constants.RECRUITMENT_CHAT_COLOR:
            _loc7_ = TYPE_RECRUITMENT;
            _loc9_ = true;
            _loc8_ = true;
            break;
         case dofus.Constants.MEETIC_CHAT_COLOR:
            _loc7_ = TYPE_MEETIC;
            _loc9_ = true;
            _loc8_ = true;
            break;
         case dofus.Constants.ADMIN_CHAT_COLOR:
            _loc7_ = TYPE_ADMIN;
            _loc8_ = true;
            break;
         case COMMANDS_CHAT_COLOR:
            _loc7_ = TYPE_COMMANDS;
            _loc8_ = false;
            break;
         case HUNT_CHAT_COLOR:
            _loc7_ = TYPE_ERRORS;
            if(sUniqId == HUNT_FOUND_ID && bSound && this.api.kernel.XTRA_LANG_FILES_LOADED)
            {
               this.api.sounds.events.getAudioManager().playEffect(this.api.lang.getEffectFromKeyname("START_FIGHT"));
            }
            break;
         case VIP_CHAT_COLOR:
            _loc7_ = TYPE_VIP;
            _loc9_ = true;
            _loc8_ = true;
            break;
         case GAME_EVENTS_CHAT_COLOR:
            _loc7_ = TYPE_GAME_EVENTS;
            _loc8_ = true;
            break;
         default:
            ank.utils.Logger.err("[Chat] Erreur : mauvaise couleur " + sText);
            return undefined;
      }
      if(_loc9_)
      {
         sText = this.addLinkWarning(sText);
         sText = this.applyInputCensorship(sText);
      }
      if(_loc8_ && this.api.kernel.NightManager.time.length)
      {
         _loc6_ = "[" + this.api.kernel.NightManager.time + "] ";
      }
      this._aMessages.push({textStyleLeft:getStyleLeft(sColor),color:sColor,text:sText,textStyleRight:"</font>",type:_loc7_,uniqId:sUniqId,timestamp:_loc6_,lf:false});
      if(this._aMessages.length > MAX_ALL_LENGTH)
      {
         this._aMessages.shift();
      }
      var oWebChat = this.api.ui.getUIComponent("Banner").webChat;
      if(oWebChat != undefined)
      {
         checkHtml(this._aMessages[this._aMessages.length - 1]);
         oWebChat.addMessage(this._aMessages[this._aMessages.length - 1]);
         return undefined;
      }
      this.refresh();
   }
   static function getStyleLeft(sColor)
   {
      return "<font color=\"#" + sColor + "\"><br />";
   }
   static function checkHtml(oMessage)
   {
      if(!oMessage.htmlSyntaxChecked)
      {
         var oResult = safeHtml(oMessage.text);
         oMessage.lf = !oResult.v || oMessage.lf;
         oMessage.text = oResult.t;
         oMessage.htmlSyntaxChecked = true;
      }
   }
   function refresh(bForceRefresh)
   {
      var oWebChat = this.api.ui.getUIComponent("Banner").webChat;
      if(oWebChat != undefined)
      {
         oWebChat.updateState();
         return undefined;
      }
      this._bForceNextRefresh = this._bForceNextRefresh || bForceRefresh == true;
      if(this._nRefreshTimer == undefined)
      {
         this._nRefreshTimer = _global.setInterval(this,"showMessages",REFRESH_DELAY);
      }
   }
   // Remettre en page tout le tchat coûte cher sous Ruffle : une seule fois pour tous les messages d'un même instant (EMU129-319)
   function showMessages()
   {
      _global.clearInterval(this._nRefreshTimer);
      this._nRefreshTimer = undefined;
      var bForceRefresh = this._bForceNextRefresh;
      this._bForceNextRefresh = false;
      // Le tchat web a pu prendre la suite entre-temps
      if(this.api.ui.getUIComponent("Banner").webChat != undefined)
      {
         return undefined;
      }
      var _loc3_ = this._aMessages.length;
      // Assemblés à la fin : recopier le texte à chaque message prenait plusieurs Mo de mémoire par affichage
      var aTexts = new Array();
      var _loc5_ = 0;
      if(_loc3_ == 0 && !bForceRefresh)
      {
         return undefined;
      }
      var _loc6_ = _loc3_ - 1;
      var _loc7_;
      var isDark = this.api.ui.getUIComponent("Banner").isChatDark;
      var sStyleLeft;
      while(_loc5_ < MAX_VISIBLE && _loc6_ >= 0)
      {
         _loc7_ = this._aMessages[_loc6_];
         if(this._aVisibleTypes[_loc7_.type] == true)
         {
            _loc5_ = _loc5_ + 1;
            checkHtml(_loc7_);
            sStyleLeft = !isDark ? _loc7_.textStyleLeft : getStyleLeft(dofus.graphics.gapi.ui.banner.WidescreenPanel.getTextColor(_loc7_.color));
            if(this.api.kernel.OptionsManager.getOption("TimestampInChat"))
            {
               aTexts.push((!_loc7_.lf ? "" : "<br/>") + sStyleLeft + _loc7_.timestamp + _loc7_.text + _loc7_.textStyleRight);
            }
            else
            {
               aTexts.push((!_loc7_.lf ? "" : "<br/>") + sStyleLeft + _loc7_.text + _loc7_.textStyleRight);
            }
         }
         _loc6_ = _loc6_ - 1;
      }
      aTexts.reverse();
      this.api.ui.getUIComponent("Banner").setChatText(aTexts.join(""));
   }
   static function safeHtml(s)
   {
      var _loc3_ = true;
      var _loc4_ = new Array();
      var _loc5_ = new Array();
      var _loc6_ = s;
      var _loc7_ = 0;
      var _loc8_ = 0;
      var _loc9_;
      var _loc10_;
      var _loc11_;
      var _loc12_;
      var _loc13_;
      var _loc14_;
      while(_loc6_.indexOf("<") > -1 && _loc7_++ < HTML_NB_PASS_MAX)
      {
         _loc9_ = _loc6_.indexOf("<");
         _loc10_ = _loc6_.indexOf(">",_loc9_) + 1;
         _loc11_ = _loc6_.substring(_loc9_,_loc10_);
         _loc12_ = _loc11_.indexOf("/") == 1;
         _loc13_ = _loc11_.indexOf("/") == _loc11_.length - 2;
         _loc14_ = !_loc12_ ? _loc11_.substring(1,_loc11_.length - 1) : _loc11_.substring(2,_loc11_.length - 1);
         _loc14_ = _loc14_.substring(0,_loc14_.indexOf(" ") <= -1 ? _loc14_.length : _loc14_.indexOf(" "));
         _loc5_[_loc8_] = {c:_loc12_,b:_loc14_};
         if(_loc13_)
         {
            _loc5_[_loc8_ = _loc8_ + 1] = {c:!_loc12_,b:_loc14_};
         }
         _loc6_ = _loc6_.substring(_loc10_);
         _loc8_ = _loc8_ + 1;
      }
      var _loc15_ = 0;
      var _loc16_;
      while(_loc15_ < _loc5_.length)
      {
         _loc16_ = _loc5_[_loc15_];
         if(_loc16_.c)
         {
            if(_loc4_[_loc16_.b] == undefined || _loc4_[_loc16_.b] == 0)
            {
               _loc3_ = false;
            }
            else
            {
               _loc4_[_loc16_.b] -= 1;
            }
         }
         else
         {
            if(_loc4_[_loc16_.b] == undefined)
            {
               _loc4_[_loc16_.b] = 0;
            }
            _loc4_[_loc16_.b] += 1;
         }
         _loc15_ = _loc15_ + 1;
      }
      for(var i in _loc4_)
      {
         if(_loc4_[i] > 0)
         {
            _loc3_ = false;
         }
      }
      if(_loc3_)
      {
         return {v:true,t:s};
      }
      return {v:false,t:s.split("<").join("&lt;").split(">").join("&gt;")};
   }
   function parseInlineItems(sMessage, aItems)
   {
      var _loc4_ = 0;
      var _loc5_;
      var _loc6_;
      var _loc7_;
      var _loc8_;
      var _loc9_;
      var _loc10_;
      var _loc11_;
      while(_loc4_ < aItems.length)
      {
         _loc5_ = Number(aItems[_loc4_]);
         _loc6_ = aItems[_loc4_ + 1];
         _loc7_ = new dofus.datacenter.Item(0,_loc5_,1,1,_loc6_,1);
         _loc8_ = "°" + _loc4_ / 2;
         _loc9_ = this.getLinkItem(_loc7_);
         _loc10_ = sMessage.indexOf(_loc8_);
         if(_loc10_ != -1)
         {
            _loc11_ = sMessage.split("");
            _loc11_.splice(_loc10_,_loc8_.length,_loc9_);
            sMessage = _loc11_.join("");
         }
         _loc4_ += 2;
      }
      return sMessage;
   }
   // Monstres liés dans un message : m[numéro] (Dofus Retro, EMU129-147)
   function encodeMonsters(sMessage, aMonsterIDs)
   {
      var i = 0;
      while(i < aMonsterIDs.length)
      {
         var sLink = "[" + this.api.lang.getMonstersText(aMonsterIDs[i]).n + "]";
         var nIndex = sMessage.indexOf(sLink);
         if(nIndex != -1)
         {
            sMessage = sMessage.substr(0,nIndex) + MONSTER_PREFIX + "[" + aMonsterIDs[i] + "]" + sMessage.substr(nIndex + sLink.length);
         }
         i = i + 1;
      }
      return sMessage;
   }
   // Succès liés dans un message : a[numéro] (Dofus Retro, EMU129-62)
   function encodeAchievements(sMessage, aAchievements)
   {
      var i = 0;
      while(i < aAchievements.length)
      {
         var sLink = "[" + aAchievements[i].name + "]";
         var nIndex = sMessage.indexOf(sLink);
         if(nIndex != -1)
         {
            sMessage = sMessage.substr(0,nIndex) + ACHIEVEMENT_PREFIX + "[" + aAchievements[i].ID + "]" + sMessage.substr(nIndex + sLink.length);
         }
         i = i + 1;
      }
      return sMessage;
   }
   function getLinkAchievement(nAchievementID)
   {
      return "<b><a href=\"asfunction:onHref,viewAchievement," + nAchievementID + "\">[" + this.api.lang.getAchievement(nAchievementID).n + "]</a></b>";
   }
   function parseInlineAchievements(sMessage)
   {
      var aParts = sMessage.split(ACHIEVEMENT_PREFIX + "[");
      var i = 1;
      while(i < aParts.length)
      {
         var nEnd = aParts[i].indexOf("]");
         var sID = aParts[i].substr(0,nEnd);
         if(nEnd != -1 && this.api.lang.getAchievement(sID) != undefined)
         {
            aParts[i] = this.getLinkAchievement(sID) + aParts[i].substr(nEnd + 1);
         }
         else
         {
            aParts[i] = ACHIEVEMENT_PREFIX + "[" + aParts[i];
         }
         i = i + 1;
      }
      return aParts.join("");
   }
   function parseInlineMonsters(sMessage)
   {
      var aParts = sMessage.split(MONSTER_PREFIX + "[");
      var i = 1;
      while(i < aParts.length)
      {
         var nEnd = aParts[i].indexOf("]");
         var sID = aParts[i].substr(0,nEnd);
         var sName = this.api.lang.getMonstersText(sID).n;
         if(nEnd != -1 && sName != undefined)
         {
            aParts[i] = "<b><a href=\"asfunction:onHref,viewBestiary," + sID + "\">[" + sName + "]</a></b>" + aParts[i].substr(nEnd + 1);
         }
         else
         {
            aParts[i] = MONSTER_PREFIX + "[" + aParts[i];
         }
         i = i + 1;
      }
      return aParts.join("");
   }
   function parseInlinePos(sMessage)
   {
      var _loc3_ = sMessage;
      var _loc4_ = 0;
      var _loc6_ = 0;
      var _loc7_ = 0;
      var _loc8_;
      var _loc9_;
      var _loc10_;
      var _loc11_;
      var _loc12_;
      var _loc13_;
      var _loc5_;
      while(_loc3_.indexOf("[") > -1 && (_loc4_++ < HTML_NB_PASS_MAX && _loc6_ < MAX_POS_REPLACE))
      {
         _loc8_ = _loc3_.indexOf("[");
         _loc9_ = _loc3_.indexOf("]",_loc8_) + 1;
         if(_loc9_ <= 0)
         {
            break;
         }
         _loc10_ = _loc3_.substring(_loc8_ + 1,_loc9_ - 1).indexOf(", ") != -1 ? ", " : ",";
         _loc11_ = _loc3_.substring(_loc8_ + 1,_loc9_ - 1).split(_loc10_);
         if(_loc11_.length == 2)
         {
            if(!_global.isNaN(_loc11_[0]) && !_global.isNaN(new ank.utils.ExtendedString(_loc11_[0]).trim().toString()))
            {
               _loc12_ = _global.parseInt(_loc11_[0]);
               _loc13_ = _global.parseInt(_loc11_[1]);
               if(Math.abs(_loc12_) < 150 && Math.abs(_loc13_) < 150)
               {
                  _loc5_ = sMessage.split(_loc3_.substring(_loc8_,_loc9_));
                  _loc6_ += _loc5_.length;
                  if(_loc6_ > MAX_POS_REPLACE)
                  {
                     break;
                  }
                  sMessage = _loc5_.join(this.getLinkCoord(_loc12_,_loc13_));
               }
            }
         }
         _loc3_ = _loc3_.substring(_loc9_);
         _loc7_ = _loc7_ + 1;
      }
      return sMessage;
   }
   function parseSecretsEmotes(sMessage)
   {
      if(!this.api.lang.getConfigText("CHAT_USE_SECRETS_EMOTES"))
      {
         return sMessage;
      }
      if(sMessage.indexOf("[love]") != -1)
      {
         sMessage = sMessage.split("[love]").join("");
         if(!this.api.datacenter.Game.isFight)
         {
            this.api.network.GameActions.onActions(";208;" + this.api.datacenter.Player.ID + ";" + this.api.datacenter.Sprites.getItemAt(this.api.datacenter.Player.ID).cellNum + ",2914,11,8,1");
         }
      }
      if(sMessage.indexOf("[rock]") != -1)
      {
         sMessage = sMessage.split("[rock]").join("");
         if(!this.api.datacenter.Game.isFight)
         {
            this.api.network.GameActions.onActions(";208;" + this.api.datacenter.Player.ID + ";" + this.api.datacenter.Sprites.getItemAt(this.api.datacenter.Player.ID).cellNum + ",2069,10,1,1");
            this.api.network.GameActions.onActions(";208;" + this.api.datacenter.Player.ID + ";" + (this.api.datacenter.Sprites.getItemAt(this.api.datacenter.Player.ID).cellNum + 1) + ",2904,11,8,3");
            this.api.network.GameActions.onActions(";208;" + this.api.datacenter.Player.ID + ";" + (this.api.datacenter.Sprites.getItemAt(this.api.datacenter.Player.ID).cellNum - 1) + ",2904,11,8,3");
            this.api.network.Chat.onSmiley(this.api.datacenter.Player.ID + "|1");
            this.api.kernel.AudioManager.playSound("SPEAK_TRIGGER_LEVEL_UP");
            this.api.network.Chat.onMessage(true,this.api.datacenter.Player.ID + "|" + this.api.datacenter.Player.Name + "|" + sMessage);
         }
         sMessage = "";
      }
      return sMessage;
   }
   function getLinkName(sName, sUniqId)
   {
      if(sUniqId != undefined && (sUniqId.length > 0 && sUniqId != ""))
      {
         return "<b><a href=\'asfunction:onHref,ShowPlayerPopupMenu," + sName + "," + sUniqId + "\'>" + sName + "</a></b>";
      }
      return "<b><a href=\'asfunction:onHref,ShowPlayerPopupMenu," + sName + "\'>" + sName + "</a></b>";
   }
   function getLinkCoord(nX, nY)
   {
      return "<b><a href=\'asfunction:onHref,updateCompass," + nX + "," + nY + "\'>[" + nX + "," + nY + "]</a></b>";
   }
   function getLinkItem(oItem)
   {
      var _loc3_ = this.addItemToBuffer(oItem);
      return "<b>[<a href=\'asfunction:onHref,ShowItemViewer," + String(_loc3_) + "\'>" + oItem.name + "</a>]</b>";
   }
   function addItemToBuffer(oItem)
   {
      if(this._nItemsBufferIDs == undefined || _global.isNaN(this._nItemsBufferIDs))
      {
         this._nItemsBufferIDs = 0;
      }
      this._nItemsBufferIDs = this._nItemsBufferIDs + 1;
      if(this._aItemsBuffer == undefined)
      {
         this._aItemsBuffer = new Array();
      }
      if(this._aItemsBuffer.length > MAX_ITEM_BUFFER_LENGTH)
      {
         this._aItemsBuffer.shift();
      }
      this._aItemsBuffer.push({id:this._nItemsBufferIDs,data:oItem});
      return this._nItemsBufferIDs;
   }
   function getItemFromBuffer(nItemID)
   {
      var _loc3_ = this._aItemsBuffer.length;
      while(_loc3_ >= 0)
      {
         if(this._aItemsBuffer[_loc3_].id == nItemID)
         {
            return this._aItemsBuffer[_loc3_].data;
         }
         _loc3_ = _loc3_ - 1;
      }
      return undefined;
   }
   static function isPonctuation(sChar)
   {
      var _loc3_ = 0;
      while(_loc3_ < PONCTUATION.length)
      {
         if(PONCTUATION[_loc3_] == sChar)
         {
            return true;
         }
         _loc3_ = _loc3_ + 1;
      }
      return false;
   }
   function addToBlacklist(sName, nClass)
   {
      if(sName != this.api.datacenter.Player.Name && !this.isBlacklisted(sName))
      {
         this._aBlacklist.push({sName:sName,nClass:nClass});
      }
   }
   function removeToBlacklist(sName)
   {
      for(var i in this._aBlacklist)
      {
         if(sName == this._aBlacklist[i].sName || sName == "*" + this._aBlacklist[i].sName)
         {
            this._aBlacklist[i] = undefined;
            this.api.ui.getUIComponent("Friends").updateIgnoreList();
            this.api.kernel.showMessage(undefined,this.api.lang.getText("TEMPORARY_NOMORE_BLACKLISTED",[sName]),"INFO_CHAT");
            return undefined;
         }
      }
   }
   function getBlacklist()
   {
      return this._aBlacklist;
   }
   function isBlacklisted(sName)
   {
      for(var i in this._aBlacklist)
      {
         if(sName.toLowerCase() == this._aBlacklist[i].sName.toLowerCase())
         {
            return true;
         }
      }
      return false;
   }
   function getMessageFromId(sUniqId)
   {
      for(var i in this._aMessages)
      {
         if(this._aMessages[i].uniqId == sUniqId)
         {
            return this._aMessages[i].text;
         }
      }
      return undefined;
   }
}
