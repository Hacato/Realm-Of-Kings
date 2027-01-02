-- ZLS Dead or Rap
local s,id=GetID()
Duel.LoadScript("rok-zls.lua")
local z=ROK_ZLS
function s.initial_effect(c)
 z.init()
 local a=Effect.CreateEffect(c)
 a:SetType(EFFECT_TYPE_ACTIVATE)
 a:SetCode(EVENT_FREE_CHAIN)
 a:SetCategory(CATEGORY_DECKDES)
 a:SetCountLimit(1,id)
 a:SetOperation(s.op)
 c:RegisterEffect(a)
 local h=Effect.CreateEffect(c)
 h:SetType(EFFECT_TYPE_SINGLE)
 h:SetCode(EFFECT_TRAP_ACT_IN_HAND)
 h:SetCondition(function(e) return not Duel.IsExistingMatchingCard(Card.IsRace,e:GetHandlerPlayer(),LOCATION_GRAVE,0,1,nil,RACE_ZOMBIE) end)
 c:RegisterEffect(h)
 local d=Effect.CreateEffect(c)
 d:SetDescription(aux.Stringid(id,1))
 d:SetType(EFFECT_TYPE_IGNITION)
 d:SetRange(LOCATION_GRAVE)
 d:SetCountLimit(1,{id,1})
 d:SetCategory(CATEGORY_SPECIAL_SUMMON)
 d:SetCondition(function(e,tp) return Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)==0 and Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)>0 end)
 d:SetCost(Cost.SelfBanish)
 d:SetTarget(s.tg)
 d:SetOperation(s.sp)
 c:RegisterEffect(d)
end
function s.op(e,tp)
 local a=Effect.CreateEffect(e:GetHandler())
 a:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
 a:SetCode(EVENT_SPSUMMON_SUCCESS)
 a:SetCondition(function(e,p,eg) return eg:IsExists(Card.IsSummonPlayer,1,nil,1-tp) end)
 a:SetOperation(function() if Duel.IsPlayerCanDiscardDeck(tp,1) then Duel.DiscardDeck(tp,1,REASON_EFFECT) end end)
 a:SetReset(RESET_PHASE+PHASE_END)
 Duel.RegisterEffect(a,tp)
end
function s.filter(c,e,tp) return z.idol(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(s.filter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,nil,e,tp)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>=2 and Duel.IsPlayerCanSpecialSummonCount(tp,2) and g:GetClassCount(Card.GetCode)>=2 and z.capacity(tp)>=2 end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE)
end
function s.sp(e,tp)
 local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.filter),tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,nil,e,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<2 or z.capacity(tp)<2 or g:GetClassCount(Card.GetCode)<2 or not Duel.IsPlayerCanSpecialSummonCount(tp,2) then return end
 local sg=aux.SelectUnselectGroup(g,e,tp,2,2,z.pair,1,tp,HINTMSG_SPSUMMON)
 if #sg==2 then Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP) end
end
