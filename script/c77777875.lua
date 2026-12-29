--Psybernetic Regeneracy
Duel.LoadScript("psyber-utility.lua")
local s,id=GetID()
local p=Psyber
function s.initial_effect(c)
 p.effect(c,0,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,nil,CATEGORY_SPECIAL_SUMMON|CATEGORY_RECOVER,nil,nil,nil,s.tg,s.op)
end
function s.sf(c,e,tp) return c:IsFaceup() and p.mon(c) and c:IsLevelAbove(8) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.sf,tp,LOCATION_EXTRA,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
 Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,500)
end
function s.op(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);local g=Duel.SelectMatchingCard(tp,s.sf,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
 if #g==0 or Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)==0 then return end
 local f=function(c) return c:IsFaceup() and c:IsRace(RACE_PSYCHIC) end
 local a=Duel.GetMatchingGroupCount(f,tp,LOCATION_MZONE,0,nil);local b=Duel.GetMatchingGroupCount(f,tp,LOCATION_REMOVED,0,nil)
 Duel.Recover(tp,a*500+b*300,REASON_EFFECT)
end
