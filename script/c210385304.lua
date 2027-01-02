--Fire Dragon
--Original MasterQuestMaster
local s,id=GetID()
local CARBON,OXY=15981690,58071123
function s.initial_effect(c)
 c:EnableReviveLimit()
 local e1=Effect.CreateEffect(c)
 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_SPSUMMON_CONDITION)
 e1:SetValue(s.splimit)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetCategory(CATEGORY_DESTROY|CATEGORY_DAMAGE)
 e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F)
 e2:SetCode(EVENT_SPSUMMON_SUCCESS)
 e2:SetTarget(s.destg)
 e2:SetOperation(s.desop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,1))
 e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e3:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP|EFFECT_FLAG_DELAY)
 e3:SetCode(EVENT_TO_GRAVE)
 e3:SetCondition(function(e) return e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD) end)
 e3:SetTarget(s.sptg)
 e3:SetOperation(s.spop)
 c:RegisterEffect(e3)
end
s.listed_names={CARBON,OXY}
s.listed_series={SET_BONDING}
function s.splimit(e,se,sp,st)
 return se and se:IsSpellTrapEffect() and se:GetHandler():IsSetCard(SET_BONDING)
end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 local g=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_MZONE,LOCATION_MZONE,e:GetHandler())
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,0,0)
 Duel.SetPossibleOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,#g*800)
end
function s.desop(e,tp)
 local g=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_MZONE,LOCATION_MZONE,e:GetHandler())
 local ct=Duel.Destroy(g,REASON_EFFECT)
 if ct>0 then Duel.Damage(1-tp,ct*800,REASON_EFFECT) end
end
function s.spfilter(c,e,tp)
 return c:IsCode(CARBON,OXY) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.gcheck(g)
 return g:IsExists(function(c,g) return c:IsCode(CARBON) and g:IsExists(Card.IsCode,2,c,OXY) end,1,nil,g)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE,0,nil,e,tp)
 if chk==0 then
  return Duel.GetLocationCount(tp,LOCATION_MZONE)>=3 and not Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT)
   and aux.SelectUnselectGroup(g,e,tp,3,3,s.gcheck,0)
 end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,3,tp,LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE)
end
function s.spop(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<3 or Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then return end
 local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE,0,nil,e,tp)
 if not aux.SelectUnselectGroup(g,e,tp,3,3,s.gcheck,0) then return end
 local sg=aux.SelectUnselectGroup(g,e,tp,3,3,s.gcheck,1,tp,HINTMSG_SPSUMMON)
 if #sg==3 then Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP) end
end
