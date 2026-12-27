class dofus.datacenter.LocalPlayer extends dofus.utils.ApiElement
{
   var Emotes;
   var InteractionsManager;
   var Inventory;
   var InventoryShortcuts;
   var ItemSets;
   var Jobs;
   var Spells;
   var SpellsManager;
   var _aFullStats;
   var _bXpLocked = false;
   var _agility;
   var _bCraftPublicMode;
   var _bInParty;
   var _intelligence;
   var _nAP;
   var _nAgilityTotal;
   var _nAgilityXtra;
   var _nBonusPoints;
   var _nBonusPointsSpell;
   var _nChance;
   var _nChanceXtra;
   var _nColor1;
   var _nColor2;
   var _nColor3;
   var _nCriticalHitBonus;
   var _nCurrentJobID;
   var _nCurrentWeight;
   var _nDiscernment;
   var _nEnergy;
   var _nEnergyMax;
   var _nForce;
   var _nForceXtra;
   var _nGuild;
   var _nInitiative;
   var _nIntelligenceXtra;
   var _nKama;
   var _nLP;
   var _nLPMax;
   var _nLevel;
   var _nMP;
   var _nMaxSummonedCreatures;
   var _nMaxWeight;
   var _nMountXPPercent;
   var _nRangeModerator;
   var _nRestrictions;
   var _nSex;
   var _nVitality;
   var _nVitalityXtra;
   var _nWisdom;
   var _nWisdomXtra;
   var _nXP;
   var _nXPHigh;
   var _nXPLow;
   var _oAlignment;
   var _oFakeAlignment;
   var _oMount;
   var _oRank;
   var _oSpecialization;
   var _oWeaponItem;
   var _sID;
   var _sName;
   var api;
   var currentUseObject;
   var dispatchEvent;
   var summonedCreaturesID;
   var isAuthorized = false;
   var haveFakeAlignment = false;
   var _nSummonedCreatures = 0;
   var _bIsRiding = false;
   function LocalPlayer(oAPI)
   {
      super();
      this.initialize(oAPI);
   }
   var _oHuntMatchmakingStatus;
   function initialize(oAPI)
   {
      super.initialize(oAPI);
      mx.events.EventDispatcher.initialize(this);
      this.clean();
      mx.events.EventDispatcher.initialize(this);
   }
   function clean()
   {
      this.SpellsManager = new dofus.managers.SpellsManager(this);
      this.InteractionsManager = new dofus.managers.InteractionsManager(this,this.api);
      this.Inventory = new ank.utils.ExtendedArray();
      this.InventoryShortcuts = new ank.utils.ExtendedObject();
      this.ItemSets = new ank.utils.ExtendedObject();
      this.Jobs = new ank.utils.ExtendedArray();
      this.Spells = new ank.utils.ExtendedArray();
      this.Emotes = new ank.utils.ExtendedObject();
      this.clearSummon();
      this._bCraftPublicMode = false;
      this._bInParty = false;
   }
   function clearSummon()
   {
      this._nSummonedCreatures = 0;
      this._nMaxSummonedCreatures = 1;
      this.summonedCreaturesID = new Object();
   }
   function get clip()
   {
      return this.api.datacenter.Sprites.getItemAt(this._sID).mc;
   }
   function get data()
   {
      return this.api.datacenter.Sprites.getItemAt(this._sID);
   }
   function get isCurrentPlayer()
   {
      return this.api.datacenter.Game.currentPlayerID == this._sID;
   }
   function set ID(value)
   {
      this._sID = value;
   }
   function get ID()
   {
      return this._sID;
   }
   function set Name(value)
   {
      this._sName = String(value);
   }
   function get Name()
   {
      return this._sName;
   }
   function set Guild(value)
   {
      this._nGuild = Number(value);
   }
   function get Guild()
   {
      return this._nGuild;
   }
   function set Level(value)
   {
      this._nLevel = Number(value);
      this.dispatchEvent({type:"levelChanged",value:value});
   }
   function get Level()
   {
      return this._nLevel;
   }
   function set Sex(value)
   {
      this._nSex = Number(value);
   }
   function get Sex()
   {
      return this._nSex;
   }
   function set color1(value)
   {
      this._nColor1 = Number(value);
   }
   function get color1()
   {
      return this._nColor1;
   }
   function set color2(value)
   {
      this._nColor2 = Number(value);
   }
   function get color2()
   {
      return this._nColor2;
   }
   function set color3(value)
   {
      this._nColor3 = Number(value);
   }
   function get color3()
   {
      return this._nColor3;
   }
   function set LP(value)
   {
      this._nLP = Number(value) <= 0 ? 0 : Number(value);
      this.dispatchEvent({type:"lpChanged",value:value});
   }
   function get LP()
   {
      return this._nLP;
   }
   function set LPmax(value)
   {
      this._nLPMax = Number(value);
      this.dispatchEvent({type:"lpmaxChanged",value:value});
   }
   function get LPmax()
   {
      return this._nLPMax;
   }
   function set AP(value)
   {
      this._nAP = Number(value);
      this.data.AP = Number(value);
      this.dispatchEvent({type:"apChanged",value:value});
   }
   function get AP()
   {
      return this._nAP;
   }
   function set MP(value)
   {
      this._nMP = Number(value);
      this.data.MP = Number(value);
      this.dispatchEvent({type:"mpChanged",value:value});
   }
   function get MP()
   {
      return this._nMP;
   }
   function set Kama(value)
   {
      this._nKama = Number(value);
      this.dispatchEvent({type:"kamaChanged",value:value});
   }
   function get Kama()
   {
      return this._nKama;
   }
   function set XPlow(value)
   {
      this._nXPLow = Number(value);
   }
   function get XPlow()
   {
      return this._nXPLow;
   }
   function set XP(value)
   {
      this._nXP = Number(value);
      this.dispatchEvent({type:"xpChanged",value:value});
   }
   function get XP()
   {
      return this._nXP;
   }
   function set XPhigh(value)
   {
      this._nXPHigh = Number(value);
   }
   function get XPhigh()
   {
      return this._nXPHigh;
   }
   function set Initiative(value)
   {
      this._nInitiative = Number(value);
      this.dispatchEvent({type:"initiativeChanged",value:value});
   }
   function get Initiative()
   {
      return this._nInitiative;
   }
   function set Discernment(value)
   {
      this._nDiscernment = Number(value);
      this.dispatchEvent({type:"discernmentChanged",value:value});
   }
   function get Discernment()
   {
      return this._nDiscernment;
   }
   function set Force(value)
   {
      this._nForce = Number(value);
      this.dispatchEvent({type:"forceChanged",value:value});
   }
   function get Force()
   {
      return this._nForce;
   }
   function set ForceXtra(value)
   {
      this._nForceXtra = Number(value);
      this.dispatchEvent({type:"forceXtraChanged",value:value});
   }
   function get ForceXtra()
   {
      return this._nForceXtra;
   }
   function set Vitality(value)
   {
      this._nVitality = Number(value);
      this.dispatchEvent({type:"vitalityChanged",value:value});
   }
   function get Vitality()
   {
      return this._nVitality;
   }
   function set VitalityXtra(value)
   {
      this._nVitalityXtra = Number(value);
      this.dispatchEvent({type:"vitalityXtraChanged",value:value});
   }
   function get VitalityXtra()
   {
      return this._nVitalityXtra;
   }
   function set Wisdom(value)
   {
      this._nWisdom = Number(value);
      this.dispatchEvent({type:"wisdomChanged",value:value});
   }
   function get Wisdom()
   {
      return this._nWisdom;
   }
   function set WisdomXtra(value)
   {
      this._nWisdomXtra = Number(value);
      this.dispatchEvent({type:"wisdomXtraChanged",value:value});
   }
   function get WisdomXtra()
   {
      return this._nWisdomXtra;
   }
   function set Chance(value)
   {
      this._nChance = Number(value);
      this.dispatchEvent({type:"chanceChanged",value:value});
   }
   function get Chance()
   {
      return this._nChance;
   }
   function set ChanceXtra(value)
   {
      this._nChanceXtra = Number(value);
      this.dispatchEvent({type:"chanceXtraChanged",value:value});
   }
   function get ChanceXtra()
   {
      return this._nChanceXtra;
   }
   function set Agility(value)
   {
      this._agility = Number(value);
      this.dispatchEvent({type:"agilityChanged",value:value});
   }
   function get Agility()
   {
      return this._agility;
   }
   function set AgilityXtra(value)
   {
      this._nAgilityXtra = Number(value);
      this.dispatchEvent({type:"agilityXtraChanged",value:value});
   }
   function get AgilityXtra()
   {
      return this._nAgilityXtra;
   }
   function set AgilityTotal(value)
   {
      this._nAgilityTotal = Number(value);
      this.dispatchEvent({type:"agilityTotalChanged",value:value});
   }
   function get AgilityTotal()
   {
      return this._nAgilityTotal;
   }
   function set Intelligence(value)
   {
      this._intelligence = Number(value);
      this.dispatchEvent({type:"intelligenceChanged",value:value});
   }
   function get Intelligence()
   {
      return this._intelligence;
   }
   function set IntelligenceXtra(value)
   {
      this._nIntelligenceXtra = Number(value);
      this.dispatchEvent({type:"intelligenceXtraChanged",value:value});
   }
   function get IntelligenceXtra()
   {
      return this._nIntelligenceXtra;
   }
   function set BonusPoints(value)
   {
      this._nBonusPoints = Number(value);
      this.dispatchEvent({type:"bonusPointsChanged",value:value});
   }
   function get BonusPoints()
   {
      return this._nBonusPoints;
   }
   function set BonusPointsSpell(value)
   {
      this._nBonusPointsSpell = Number(value);
      this.dispatchEvent({type:"bonusSpellsChanged",value:value});
   }
   function get BonusPointsSpell()
   {
      return this._nBonusPointsSpell;
   }
   function set RangeModerator(value)
   {
      this._nRangeModerator = Number(value);
      this.dispatchEvent({type:"rangeChanged",value:value});
   }
   function get RangeModerator()
   {
      return this._nRangeModerator;
   }
   function set Energy(value)
   {
      this._nEnergy = Number(value);
      this.dispatchEvent({type:"energyChanged",value:value});
   }
   function get Energy()
   {
      return this._nEnergy;
   }
   function set EnergyMax(value)
   {
      this._nEnergyMax = Number(value);
      this.dispatchEvent({type:"energyMaxChanged",value:value});
   }
   function get EnergyMax()
   {
      return this._nEnergyMax;
   }
   function set SummonedCreatures(value)
   {
      this._nSummonedCreatures = Number(value);
   }
   function get SummonedCreatures()
   {
      return this._nSummonedCreatures;
   }
   function set MaxSummonedCreatures(value)
   {
      this._nMaxSummonedCreatures = Number(value);
      this.dispatchEvent({type:"summonChanged",value:value});
   }
   function get MaxSummonedCreatures()
   {
      return this._nMaxSummonedCreatures;
   }
   function set CriticalHitBonus(value)
   {
      this._nCriticalHitBonus = Number(value);
   }
   function get CriticalHitBonus()
   {
      return this._nCriticalHitBonus;
   }
   function get weaponItem()
   {
      return this._oWeaponItem;
   }
   // Le joueur a verrouillé son expérience : il n'en gagne plus (Dofus Retro)
   function set isXpLocked(value)
   {
      this._bXpLocked = value;
      this.dispatchEvent({type:"xpLockedChanged",value:value});
   }
   function get isXpLocked()
   {
      return this._bXpLocked;
   }
   // Avancée dans le niveau, de 0 à 100
   function get xpPercent()
   {
      return Math.floor((this.XP - this.XPlow) / (this.XPhigh - this.XPlow) * 100);
   }
   function set FullStats(value)
   {
      this._aFullStats = value;
      this.dispatchEvent({type:"fullStatsChanged",value:value});
   }
   function get FullStats()
   {
      return this._aFullStats;
   }
   function set currentJobID(value)
   {
      if(value == undefined)
      {
         delete this._nCurrentJobID;
      }
      else
      {
         this._nCurrentJobID = Number(value);
      }
      this.dispatchEvent({type:"currentJobChanged",value:value});
   }
   function get currentJobID()
   {
      return this._nCurrentJobID;
   }
   function get currentJob()
   {
      var _loc2_ = this.Jobs.findFirstItem("id",this._nCurrentJobID);
      return _loc2_.item;
   }
   function set currentWeight(value)
   {
      this._nCurrentWeight = value;
      this.dispatchEvent({type:"currentWeightChanged",value:value});
   }
   function get currentWeight()
   {
      return this._nCurrentWeight;
   }
   function set maxWeight(value)
   {
      this._nMaxWeight = value;
      this.dispatchEvent({type:"maxWeightChanged",value:value});
   }
   function get maxWeight()
   {
      return this._nMaxWeight;
   }
   function get isMutant()
   {
      return this.data instanceof dofus.datacenter.Mutant;
   }
   function set restrictions(value)
   {
      this._nRestrictions = value;
   }
   function get restrictions()
   {
      return this._nRestrictions;
   }
   function set specialization(value)
   {
      this._oSpecialization = value;
      this.dispatchEvent({type:"specializationChanged",value:value});
   }
   function get specialization()
   {
      return this._oSpecialization;
   }
   function set alignment(value)
   {
      this._oAlignment = value;
      this.dispatchEvent({type:"alignmentChanged",alignment:value});
   }
   function get alignment()
   {
      return this._oAlignment;
   }
   function set huntMatchmakingStatus(value)
   {
      this._oHuntMatchmakingStatus = value;
      this.dispatchEvent({type:"huntMatchmakingStatusChanged",status:value});
   }
   function get huntMatchmakingStatus()
   {
      return this._oHuntMatchmakingStatus;
   }
   function set fakeAlignment(value)
   {
      this._oFakeAlignment = value;
   }
   function get fakeAlignment()
   {
      return this._oFakeAlignment;
   }
   function set rank(value)
   {
      this._oRank = value;
      this.dispatchEvent({type:"rankChanged",rank:value});
   }
   function get rank()
   {
      return this._oRank;
   }
   function set mount(value)
   {
      this._oMount = value;
      this.dispatchEvent({type:"mountChanged",mount:value});
   }
   function get mount()
   {
      return this._oMount;
   }
   function get isRiding()
   {
      return this._bIsRiding;
   }
   function set isRiding(value)
   {
      this._bIsRiding = value;
   }
   function set mountXPPercent(value)
   {
      this._nMountXPPercent = value;
      this.dispatchEvent({type:"mountXPPercentChanged",value:value});
   }
   function get mountXPPercent()
   {
      return this._nMountXPPercent;
   }
   function set craftPublicMode(value)
   {
      this._bCraftPublicMode = value;
      this.dispatchEvent({type:"craftPublicModeChanged",value:value});
   }
   function get craftPublicMode()
   {
      return this._bCraftPublicMode;
   }
   function set inParty(value)
   {
      this._bInParty = value;
      this.dispatchEvent({type:"inPartyChanged",inParty:value});
   }
   function get inParty()
   {
      return this._bInParty;
   }
   function get canAssault()
   {
      return (this._nRestrictions & 1) != 1;
   }
   function get canChallenge()
   {
      return (this._nRestrictions & 2) != 2;
   }
   function get canExchange()
   {
      return (this._nRestrictions & 4) != 4;
   }
   function get canAttack()
   {
      return (this._nRestrictions & 8) == 8;
   }
   function get canChatToAll()
   {
      return (this._nRestrictions & 0x10) != 16;
   }
   function get canBeMerchant()
   {
      return (this._nRestrictions & 0x20) != 32;
   }
   function get canUseObject()
   {
      return (this._nRestrictions & 0x40) != 64;
   }
   function get cantInteractWithTaxCollector()
   {
      return (this._nRestrictions & 0x80) == 128;
   }
   function get canUseInteractiveObjects()
   {
      return (this._nRestrictions & 0x0100) != 256;
   }
   function get cantSpeakNPC()
   {
      return (this._nRestrictions & 0x0200) == 512;
   }
   function get canAttackDungeonMonstersWhenMutant()
   {
      return (this._nRestrictions & 0x1000) == 4096;
   }
   function get canMoveInAllDirections()
   {
      return (this._nRestrictions & 0x2000) == 8192;
   }
   function get canAttackMonstersAnywhereWhenMutant()
   {
      return (this._nRestrictions & 0x4000) == 16384;
   }
   function get cantInteractWithPrism()
   {
      return (this._nRestrictions & 0x8000) == 32768;
   }
   function reset()
   {
      this.currentUseObject = null;
   }
   function updateLP(dLP)
   {
      dLP = Number(dLP);
      if(this.LP + dLP > this.LPmax)
      {
         dLP = this.LPmax - this.LP;
      }
      this.LP += dLP;
   }
   function hasEnoughAP(wantedAP)
   {
      return this.data.AP >= wantedAP;
   }
   function addItem(oItem)
   {
      if(oItem.position == 1)
      {
         this.setWeaponItem(oItem);
      }
      this.Inventory.push(oItem);
   }
   function updateItem(oNewItem)
   {
      var _loc3_ = this.Inventory.findFirstItem("ID",oNewItem.ID);
      if(_loc3_.item.ID == oNewItem.ID && _loc3_.item.maxSkin != oNewItem.maxSkin)
      {
         if(!_loc3_.item.isLeavingItem && oNewItem.isLeavingItem)
         {
            this.api.kernel.SpeakingItemsManager.triggerPrivateEvent(dofus.managers.SpeakingItemsManager.SPEAK_TRIGGER_ASSOCIATE);
         }
         if(_loc3_.item.isLeavingItem && oNewItem.isLeavingItem)
         {
            this.api.kernel.SpeakingItemsManager.triggerPrivateEvent(dofus.managers.SpeakingItemsManager.SPEAK_TRIGGER_LEVEL_UP);
         }
      }
      this.Inventory.updateItem(_loc3_.index,oNewItem);
   }
   function updateItemQuantity(nItemNum, nQuantity)
   {
      var _loc4_ = this.Inventory.findFirstItem("ID",nItemNum);
      var _loc5_ = _loc4_.item;
      _loc5_.Quantity = nQuantity;
      this.Inventory.updateItem(_loc4_.index,_loc5_);
   }
   function updateItemPosition(nItemNum, nPosition)
   {
      var _loc4_ = this.Inventory.findFirstItem("ID",nItemNum);
      var _loc5_ = _loc4_.item;
      if(_loc5_.position == 1)
      {
         this.setWeaponItem();
      }
      else if(nPosition == 1)
      {
         this.setWeaponItem(_loc5_);
      }
      _loc5_.position = nPosition;
      this.Inventory.updateItem(_loc4_.index,_loc5_);
   }
   function dropItem(nItemNum)
   {
      var _loc3_ = this.Inventory.findFirstItem("ID",nItemNum);
      if(_loc3_.item.position == 1)
      {
         this.setWeaponItem();
      }
      this.Inventory.removeItems(_loc3_.index,1);
   }
   function updateSpell(oSpell)
   {
      var _loc3_ = this.Spells.findFirstItem("ID",oSpell.ID);
      if(_loc3_.index != -1)
      {
         oSpell.position = _loc3_.item.position;
         this.Spells.updateItem(_loc3_.index,oSpell);
      }
      else
      {
         this.Spells.push(oSpell);
      }
   }
   function updateSpellPosition(oSpell)
   {
      var _loc3_ = this.Spells.findFirstItem("position",oSpell.position);
      var _loc4_ = this.Spells.findFirstItem("ID",oSpell.ID);
      if(_loc3_.index != -1)
      {
         _loc3_.item.position = undefined;
         this.Spells.updateItem(_loc3_.index,oSpell);
      }
      if(_loc4_.index != -1)
      {
         this.Spells.updateItem(_loc3_.index,oSpell);
      }
      else
      {
         this.Spells.push(oSpell);
      }
   }
   function removeSpell(nID)
   {
      var _loc3_ = this.Spells.findFirstItem("ID",nID);
      if(_loc3_.index != -1)
      {
         this.Spells.removeItems(_loc3_.index,1);
      }
   }
   function canBoost(nCharacID)
   {
      if(this.api.datacenter.Game.isRunning)
      {
         return false;
      }
      var _loc3_ = this.getBoostCostAndCountForCharacteristic(nCharacID).cost;
      if(this._nBonusPoints >= _loc3_)
      {
         return true;
      }
      return false;
   }
   function getBoostCostAndCountForCharacteristic(nCharacID)
   {
      var _loc3_ = this.api.lang.getClassText(this._nGuild)["b" + nCharacID];
      var _loc4_ = 1;
      var _loc5_ = 1;
      var _loc6_ = 0;
      switch(nCharacID)
      {
         case 10:
            _loc6_ = this._nForce;
            break;
         case 11:
            _loc6_ = this._nVitality;
            break;
         case 12:
            _loc6_ = this._nWisdom;
            break;
         case 13:
            _loc6_ = this._nChance;
            break;
         case 14:
            _loc6_ = this._agility;
            break;
         case 15:
            _loc6_ = this._intelligence;
      }
      var _loc7_ = 0;
      var _loc8_;
      while(_loc7_ < _loc3_.length)
      {
         _loc8_ = _loc3_[_loc7_][0];
         if(_loc6_ < _loc8_)
         {
            break;
         }
         _loc4_ = _loc3_[_loc7_][1];
         _loc5_ = _loc3_[_loc7_][2] != undefined ? _loc3_[_loc7_][2] : 1;
         _loc7_ = _loc7_ + 1;
      }
      // Nombre de crans que le capital permet, sans dépasser le palier de prix en cours
      var nPossible = Math.floor(this._nBonusPoints / _loc4_);
      if(_loc7_ < _loc3_.length)
      {
         nPossible = Math.min(nPossible,Math.ceil((_loc3_[_loc7_][0] - _loc6_) / _loc5_));
      }
      return {cost:_loc4_,count:_loc5_,possibleCount:nPossible};
   }
   function isAtHome(nMapID)
   {
      var _loc3_ = Number(this.api.lang.getHousesMapText(nMapID));
      if(_loc3_ != undefined)
      {
         return this.api.datacenter.Houses.getItemAt(_loc3_).localOwner;
      }
      return false;
   }
   function clearEmotes()
   {
      this.Emotes = new ank.utils.ExtendedObject();
   }
   function addEmote(nEmoteID)
   {
      this.Emotes.addItemAt(nEmoteID,true);
   }
   function hasEmote(nEmoteID)
   {
      return this.Emotes.getItemAt(nEmoteID) == true;
   }
   function updateCloseCombat()
   {
      this.Spells[0] = new dofus.datacenter.CloseCombat(this._oWeaponItem,this._nGuild);
   }
   function setWeaponItem(oItem)
   {
      this._oWeaponItem = oItem;
      this.updateCloseCombat();
   }
}
