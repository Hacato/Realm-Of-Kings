-- ZLS Death Musume
local s,id=GetID()
Duel.LoadScript("rok-zls.lua")
local z=ROK_ZLS
function s.initial_effect(c)
 z.init()
 local a=Effect.CreateEffect(c)
 a:SetType(EFFECT_TYPE_ACTIVATE)
 a:SetCode(EVENT_FREE_CHAIN)
 a:SetCountLimit(1,id)
 a:SetCategory(CATEGORY_DECKDES)
 a:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsPlayerCanDiscardDeck(tp,7) end Duel.SetOperationInfo(0,CATEGORY_DECKDES,nil,0,tp,7) end)
 a:SetOperation(function(e,tp) Duel.DiscardDeck(tp,7,REASON_EFFECT) end)
 c:RegisterEffect(a)
 local h=Effect.CreateEffect(c)
 h:SetType(EFFECT_TYPE_SINGLE)
 h:SetCode(EFFECT_TRAP_ACT_IN_HAND)
 h:SetCondition(function(e) return not Duel.IsExistingMatchingCard(z.party,e:GetHandlerPlayer(),LOCATION_MZONE,0,1,nil) end)
 c:RegisterEffect(h)
 local b=Effect.CreateEffect(c)
 b:SetDescription(aux.Stringid(id,1))
 b:SetType(EFFECT_TYPE_IGNITION)
 b:SetRange(LOCATION_GRAVE)
 b:SetCountLimit(1,{id,1},EFFECT_COUNT_CODE_DUEL)
 b:SetCategory(CATEGORY_REMOVE)
 b:SetCondition(function(e,tp) return z.idolcount(tp)==0 and Duel.GetCustomActivityCount(z.COUNTER,tp,ACTIVITY_SPSUMMON)==0 end)
 b:SetCost(s.cost)
 b:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and not e:GetHandler():IsForbidden() end end)
 b:SetOperation(s.op)
 c:RegisterEffect(b)
end
function s.rf(c) return z.idol(c) and c:IsAbleToRemove() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.rf,tp,LOCATION_GRAVE,0,1,nil) and Duel.GetCustomActivityCount(z.COUNTER,tp,ACTIVITY_SPSUMMON)==0 end
 local l=Effect.CreateEffect(e:GetHandler())
 l:SetType(EFFECT_TYPE_FIELD)
 l:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
 l:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
 l:SetTargetRange(1,0)
 l:SetTarget(function(e,c) return c:IsSetCard(z.SET) end)
 l:SetReset(RESET_PHASE+PHASE_END)
 Duel.RegisterEffect(l,tp)
end
function s.op(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
 local g=Duel.GetMatchingGroup(s.rf,tp,LOCATION_GRAVE,0,nil)
 if #g==0 then return end
 local sg=aux.SelectUnselectGroup(g,e,tp,1,math.min(7,#g),z.pair,1,tp,HINTMSG_REMOVE)
 if #sg==0 or Duel.Remove(sg,POS_FACEUP,REASON_EFFECT)==0 then return end
 if not z.place(c,tp,c) then return end
 for tc in sg:Iter() do if tc:IsLocation(LOCATION_REMOVED) then c:CopyEffect(tc:GetOriginalCode(),RESET_EVENT+RESETS_STANDARD,1) end end
end
