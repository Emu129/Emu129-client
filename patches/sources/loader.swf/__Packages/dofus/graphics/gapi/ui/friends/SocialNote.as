// Note personnelle sur un ami ou un ennemi, commune aux joueurs connectés et déconnectés, comme dans Dofus Retro (EMU129-144)
class dofus.graphics.gapi.ui.friends.SocialNote
{
   function SocialNote()
   {
   }
   static function getTooltip(oApi, oContact)
   {
      var sTooltip = oApi.lang.getText("PSEUDO_DOFUS",[oContact.account]);
      if(oContact.note != undefined && oContact.note != "")
      {
         sTooltip += "\n\n<i>" + oContact.note + "</i>";
      }
      return sTooltip;
   }
   static function edit(oApi, oContact, oListener)
   {
      var sTitle = oApi.lang.getText("SOCIAL_NOTE_TITLE",[oContact.account]);
      var mcWindow = oApi.ui.loadUIComponent("EditSocialNote","EditSocialNote",{title:sTitle,contact:oContact});
      mcWindow.addEventListener("save",oListener);
   }
   static function store(oApi, oContact, sNote)
   {
      oContact.note = sNote;
      var oNetwork = oContact.type != dofus.graphics.gapi.ui.Friends.ENEMY_TYPE ? oApi.network.Friends : oApi.network.Enemies;
      oNetwork.editSocialNote(oContact.account,sNote);
   }
}
