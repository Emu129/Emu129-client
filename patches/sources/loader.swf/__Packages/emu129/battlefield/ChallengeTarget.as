// Cible du challenge survolé, montrée tant que la souris reste sur son icône (EMU129-280)
class emu129.battlefield.ChallengeTarget
{
   var _mcBattlefield;
   var _nAskTime;
   var _nLastFlagID;
   var _nLastFlagTime;
   var _oChallenge;
   var _sSpriteID;
   static var ANSWER_DELAY = 2000;
   // Durée du drapeau : un nouveau survol n'en plante pas un deuxième par-dessus
   static var FLAG_DURATION = 2400;
   function ChallengeTarget(mcBattlefield)
   {
      this._mcBattlefield = mcBattlefield;
   }
   function get api()
   {
      return this._mcBattlefield.api;
   }
   // La cible change au fil du combat : le serveur donne celle du moment, par un drapeau (onFlag)
   function show(oChallenge)
   {
      this.hide();
      if(oChallenge.state != 0)
      {
         return undefined;
      }
      this._oChallenge = oChallenge;
      this._nAskTime = getTimer();
      this.api.network.Game.showFightChallengeTarget(oChallenge.id);
   }
   function hide()
   {
      if(this._sSpriteID != undefined && this.api.datacenter.Sprites.getItemAt(this._sSpriteID) != undefined)
      {
         this._mcBattlefield.selectSprite(this._sSpriteID,false);
      }
      delete this._sSpriteID;
      delete this._oChallenge;
   }
   // Le drapeau d'un monstre (numéro négatif) peu après la demande est sa réponse ; ceux des joueurs montrent une case
   function isAnswer(sSpriteID)
   {
      return Number(sSpriteID) < 0 && this._nAskTime != undefined && getTimer() - this._nAskTime < ANSWER_DELAY;
   }
   // Met la cible en évidence. Rend vrai s'il faut aussi planter le drapeau.
   function highlight(sSpriteID)
   {
      // La souris a pu quitter l'icône avant la réponse
      var oChallenge = this._oChallenge;
      if(oChallenge == undefined || !this.api.datacenter.Sprites.getItemAt(sSpriteID).isVisible)
      {
         return false;
      }
      this.hide();
      this._oChallenge = oChallenge;
      this._sSpriteID = sSpriteID;
      this._mcBattlefield.selectSprite(sSpriteID,true);
      if(this._nLastFlagID == oChallenge.id && getTimer() - this._nLastFlagTime < FLAG_DURATION)
      {
         return false;
      }
      this._nLastFlagID = oChallenge.id;
      this._nLastFlagTime = getTimer();
      return true;
   }
}
