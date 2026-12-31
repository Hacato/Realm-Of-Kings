--Black Luster Soldier, the Chaos Blue Magician
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Ritual.AddWholeLevelTribute(c,aux.FilterBoolFunction(Card.IsSetCard,SET_CHAOS))
 c:EnableCounterPermit(COUNTER_SPELL)
 c:SetCounterLimit(COUNTER_SPELL,3)
 local e0=Effect.CreateEffect(c)
 e0:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
 e0:SetCode(EVENT_CHAINING)
 e0:SetRange(LOCATION_MZONE)
 e0:SetOperation(aux.chainreg)
 c:RegisterEffect(e0)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 e1:SetCode(EVENT_CHAIN_SOLVED)
 e1:SetRange(LOCATION_MZONE)
 e1:SetOperation(function(e,tp,eg,ep,ev,re) if re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:IsSpellEffect() and e:GetHandler():GetFlagEffect(1)>0 then e:GetHandler():AddCounter(COUNTER_SPELL,1) end end)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e2:SetType(EFFECT_TYPE_QUICK_O)
 e2:SetCode(EVENT_FREE_CHAIN)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCountLimit(1,id)
 e2:SetCost(s.spcost)
 e2:SetTarget(s.sptg)
 e2:SetOperation(s.spop)
 c:RegisterEffect(e2)
end
s.listed_names={21082832}
s.counter_place_list={COUNTER_SPELL}
s.listed_series={SET_CHAOS,SET_BLACK_LUSTER_SOLDIER,SET_GAIA_THE_FIERCE_KNIGHT}
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return c:GetCounter(COUNTER_SPELL)>0 and c:IsReleasable() end
 e:SetLabel(c:GetCounter(COUNTER_SPELL))
 Duel.Release(c,REASON_COST)
end
function s.spfilter(c,e,tp)
 return c:IsMonster() and c:IsSetCard({SET_BLACK_LUSTER_SOLDIER,SET_GAIA_THE_FIERCE_KNIGHT}) and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then
  local c=e:GetHandler()
  return Duel.GetMZoneCount(tp,c)>0 and (Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE,0,1,c,e,tp) or (c:IsReleasable() and c:IsStatus(STATUS_PROC_COMPLETE) and Duel.IsPlayerCanSpecialSummonMonster(tp,id,SET_BLACK_LUSTER_SOLDIER,TYPE_MONSTER|TYPE_EFFECT|TYPE_RITUAL,2000,2000,4,RACE_SPELLCASTER,ATTRIBUTE_LIGHT,POS_FACEUP,tp)))
 end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE)
end
function s.spop(e,tp)
 local ft=math.min(Duel.GetLocationCount(tp,LOCATION_MZONE),e:GetLabel())
 if Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then ft=math.min(ft,1) end
 if ft<=0 then return end
 local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE,0,nil,e,tp)
 if #g==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local sg=g:Select(tp,1,math.min(ft,#g),nil)
 if #sg>0 then Duel.SpecialSummon(sg,0,tp,tp,true,false,POS_FACEUP) end
end
