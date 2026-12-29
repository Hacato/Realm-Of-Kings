-- OTNN Tails Emergency
-- Scripted by Raivost; materials and native Xyz procedure repaired.
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetTarget(s.target)
 e:SetOperation(s.activate)
 c:RegisterEffect(e)
end
function s.filter(c,e,tp)
 return c:IsRace(RACE_WARRIOR) and c:GetLevel()>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.xyzfilter(c,e,tp)
 return c:IsSetCard(0x993) and c:IsCode(99930010,99930020,99930030)
  and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false)
end
function s.same(c,g)
 return g:IsExists(function(tc,lv) return tc:GetLevel()==lv end,1,c,c:GetLevel())
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then
  local g=Duel.GetMatchingGroup(s.filter,tp,LOCATION_GRAVE|LOCATION_DECK,0,nil,e,tp)
  return Duel.GetLocationCount(tp,LOCATION_MZONE)>=2 and not Duel.IsPlayerAffectedByEffect(tp,59822133)
   and g:IsExists(s.same,1,nil,g) and Duel.IsExistingMatchingCard(s.xyzfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp)
 end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,tp,LOCATION_GRAVE|LOCATION_DECK)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<2 or Duel.IsPlayerAffectedByEffect(tp,59822133) then return end
 local mg=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.filter),tp,LOCATION_GRAVE|LOCATION_DECK,0,nil,e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=mg:FilterSelect(tp,s.same,1,1,nil,mg)
 local tc=g:GetFirst()
 if not tc then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 g:Merge(mg:FilterSelect(tp,Card.IsLevel,1,1,tc,tc:GetLevel()))
 if #g~=2 then return end
 local atk=g:GetSum(Card.GetLevel)*100
 if Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)~=2 then return end
 Duel.BreakEffect()
 local xyzs=Duel.GetMatchingGroup(function(c) return s.xyzfilter(c,e,tp) and c:IsXyzSummonable(nil,g,2,2) end,tp,LOCATION_EXTRA,0,nil)
 if #xyzs==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local xyz=xyzs:Select(tp,1,1,nil):GetFirst()
 local w=Effect.CreateEffect(e:GetHandler())
 w:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 w:SetCode(EVENT_SPSUMMON_SUCCESS)
 w:SetCondition(function(ef,_,eg) return eg:IsContains(xyz) and xyz:IsSummonType(SUMMON_TYPE_XYZ) end)
 w:SetOperation(function(ef)
  local ee=Effect.CreateEffect(ef:GetOwner());ee:SetType(EFFECT_TYPE_SINGLE);ee:SetCode(EFFECT_UPDATE_ATTACK)
  ee:SetValue(atk);ee:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END);xyz:RegisterEffect(ee)
  ef:Reset()
 end)
 w:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(w,tp)
 Duel.XyzSummon(tp,xyz,nil,g,2,2)
end
