local s,id=GetID()
Duel.LoadScript("nemleria_custom.lua")
local N=NemleriaCustom
s.listed_series={N.SET}
s.listed_names={N.DREAM}
function s.initial_effect(c)
 N.effect(c,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN)
 N.protect_bedroom(c)
 N.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_FZONE,0,id,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return math.floor(N.fd(tp)/2)>0 and Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=math.floor(N.fd(tp)/2) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 end
 end,function(e,tp)
  if not c:IsRelateToEffect(e) then return end
  local ct=math.floor(N.fd(tp)/2);if ct<=0 or Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)<ct then return end
  Duel.DisableShuffleCheck();local g=Duel.GetDecktopGroup(tp,ct);Duel.ConfirmDecktop(tp,ct)
  local sg=g:Filter(N.summonf,nil,e,tp);local ft=math.min(2,#sg,Duel.GetLocationCount(tp,LOCATION_MZONE))
  if Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then ft=math.min(ft,1) end
  if ft>0 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);local sel=sg:Select(tp,1,ft,nil);Duel.SpecialSummon(sel,0,tp,tp,false,false,POS_FACEUP) end
 end,function(e,tp) return N.dream(tp) end,nil,CATEGORY_SPECIAL_SUMMON)
 local tg,op=N.search(N.card,LOCATION_GRAVE)
 N.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_FZONE,1,{id,1},tg,op,nil,N.banishcost(2),CATEGORY_TOHAND)
end
