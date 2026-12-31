local s,id=GetID()
Duel.LoadScript("custompack_final.lua")
local F=CustomPackFinal
s.listed_series={F.MAG,0x99}
function s.initial_effect(c)
 Pendulum.AddProcedure(c)
 local f=function(tc,e,tp) return F.dark(tc) and tc:IsCanBeSpecialSummoned(e,0,tp,false,false) end
 F.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_PZONE,0,id,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsDestructable() and Duel.IsExistingMatchingCard(f,tp,LOCATION_DECK,0,1,nil,e,tp) end;Duel.SetOperationInfo(0,CATEGORY_DESTROY,c,1,0,0);Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
 end,function(e,tp)
  if not c:IsRelateToEffect(e) or Duel.Destroy(c,REASON_EFFECT)==0 or Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_DECK,0,1,1,nil,e,tp);if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
 end,nil,nil,CATEGORY_DESTROY|CATEGORY_SPECIAL_SUMMON)
 F.effect(c,EFFECT_TYPE_QUICK_O,EVENT_FREE_CHAIN,LOCATION_MZONE,1,{id,1},nil,function(e,tp)
  if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
  local lv=Duel.AnnounceNumber(tp,1,2,3,4,5,6,7);local ef=Effect.CreateEffect(c);ef:SetType(EFFECT_TYPE_SINGLE);ef:SetCode(EFFECT_CHANGE_LEVEL);ef:SetValue(lv);ef:SetReset(F.RESET);c:RegisterEffect(ef)
 end,function() return Duel.IsMainPhase() end,nil,CATEGORY_LVCHANGE)
 local params={nil,Fusion.CheckWithHandler(Fusion.OnFieldMat),nil,nil,Fusion.ForcedHandler}
 F.effect(c,EFFECT_TYPE_QUICK_O,EVENT_FREE_CHAIN,LOCATION_MZONE,2,{id,2},Fusion.SummonEffTG(table.unpack(params,1,5)),Fusion.SummonEffOP(table.unpack(params,1,5)),function(e,tp) return Duel.IsTurnPlayer(tp) and Duel.IsMainPhase() end,nil,CATEGORY_SPECIAL_SUMMON|CATEGORY_FUSION_SUMMON)
 local function sf(tc,e,tp) return tc:IsSynchroSummonable(c) end
 F.effect(c,EFFECT_TYPE_QUICK_O,EVENT_FREE_CHAIN,LOCATION_MZONE,3,{id,3},function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingMatchingCard(sf,tp,LOCATION_EXTRA,0,1,nil,e,tp) end
  Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
 end,function(e,tp) if c:IsRelateToEffect(e) and c:IsFaceup() then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);local tc=Duel.SelectMatchingCard(tp,sf,tp,LOCATION_EXTRA,0,1,1,nil,e,tp):GetFirst();if tc then Duel.SynchroSummon(tp,tc,c) end end end,function(e,tp) return Duel.IsTurnPlayer(1-tp) end,nil,CATEGORY_SPECIAL_SUMMON)
end
