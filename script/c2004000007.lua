local s,id=GetID()
Duel.LoadScript("nemleria_custom.lua")
local N=NemleriaCustom
s.listed_series={N.SET}
s.listed_names={N.DREAM}
function s.initial_effect(c)
 local function f(tc) return tc:IsAbleToDeck() end
 N.effect(c,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,0,id,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(f,tp,LOCATION_REMOVED,LOCATION_REMOVED,1,nil) end end,function(e,tp)
  local g=Duel.GetMatchingGroup(f,tp,LOCATION_REMOVED,LOCATION_REMOVED,nil);local ct=Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
  local ft=math.min(math.floor(ct/10),Duel.GetLocationCount(tp,LOCATION_MZONE))
  if Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then ft=math.min(ft,1) end
  local sg=Duel.GetMatchingGroup(aux.NecroValleyFilter(N.summonf),tp,LOCATION_HAND|LOCATION_GRAVE,0,nil,e,tp);ft=math.min(ft,#sg)
  if ft>0 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);Duel.SpecialSummon(sg:Select(tp,1,ft,nil),0,tp,tp,false,false,POS_FACEUP) end
 end,nil,nil,CATEGORY_TODECK|CATEGORY_SPECIAL_SUMMON)
 local function f2(tc) return tc:IsFacedown() and tc:IsAbleToRemove() end
 N.effect(c,EFFECT_TYPE_QUICK_O,EVENT_FREE_CHAIN,LOCATION_HAND|LOCATION_GRAVE,1,{id,1},function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingMatchingCard(f2,tp,LOCATION_EXTRA,0,3,nil) and Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_ONFIELD,1,nil) end
 end,function(e,tp)
  Duel.ConfirmCards(1-tp,Duel.GetFieldGroup(tp,LOCATION_EXTRA,0))
  if not Duel.IsExistingMatchingCard(f2,tp,LOCATION_EXTRA,0,3,nil) then return end
  Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_REMOVE);local g=Duel.SelectMatchingCard(1-tp,f2,1-tp,0,LOCATION_EXTRA,3,3,nil)
  if #g==3 and Duel.Remove(g,POS_FACEDOWN,REASON_EFFECT,PLAYER_NONE,1-tp)==3 then
   Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET);local tc=Duel.SelectMatchingCard(tp,Card.IsFaceup,tp,0,LOCATION_ONFIELD,1,1,nil):GetFirst()
   if tc then Duel.NegateRelatedChain(tc,RESET_TURN_SET);N.single(tc,EFFECT_DISABLE,1,N.ENDRESET);N.single(tc,EFFECT_DISABLE_EFFECT,1,N.ENDRESET) end
  end
 end,nil,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return c:IsAbleToRemoveAsCost(POS_FACEDOWN) end;Duel.Remove(c,POS_FACEDOWN,REASON_COST) end,CATEGORY_REMOVE|CATEGORY_DISABLE)
end
