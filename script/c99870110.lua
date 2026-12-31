-- ZLS Legendary Duo
local s,id=GetID()
Duel.LoadScript("rok-zls.lua")
local z=ROK_ZLS
function s.initial_effect(c)
 z.init()
 local a=Effect.CreateEffect(c)
 a:SetDescription(aux.Stringid(id,0))
 a:SetType(EFFECT_TYPE_ACTIVATE)
 a:SetCode(EVENT_FREE_CHAIN)
 a:SetCountLimit(1,id)
 a:SetProperty(EFFECT_FLAG_CARD_TARGET)
 a:SetTarget(s.tg)
 a:SetOperation(s.op)
 c:RegisterEffect(a)
 local d=Effect.CreateEffect(c)
 d:SetDescription(aux.Stringid(id,1))
 d:SetType(EFFECT_TYPE_IGNITION)
 d:SetRange(LOCATION_GRAVE)
 d:SetCountLimit(1,id)
 d:SetCost(Cost.SelfBanish)
 d:SetTarget(s.gytg)
 d:SetOperation(s.gyop)
 c:RegisterEffect(d)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return false end
 local n=Duel.GetLocationCount(tp,LOCATION_SZONE)-(e:GetHandler():IsLocation(LOCATION_HAND) and 1 or 0)
 local g=Duel.GetMatchingGroup(z.canplace,tp,LOCATION_GRAVE,0,nil,tp)
 if chk==0 then return n>=2 and z.capacity(tp)>=2 and g:GetClassCount(Card.GetCode)>=2 end
 local sg=aux.SelectUnselectGroup(g,e,tp,2,2,z.pair,1,tp,HINTMSG_TOFIELD)
 Duel.SetTargetCard(sg)
end
function s.op(e,tp)
 local g=Duel.GetTargetCards(e)
 if #g~=2 or Duel.GetLocationCount(tp,LOCATION_SZONE)<2 or z.capacity(tp)<2 then return end
 for tc in g:Iter() do z.place(tc,tp,e:GetHandler()) end
end
function s.gytg(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(z.canplace,tp,LOCATION_DECK,0,nil,tp)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>=2 and z.capacity(tp)>=2 and g:GetClassCount(Card.GetCode)>=2 end
end
function s.gyop(e,tp)
 local g=Duel.GetMatchingGroup(z.canplace,tp,LOCATION_DECK,0,nil,tp)
 if Duel.GetLocationCount(tp,LOCATION_SZONE)<2 or z.capacity(tp)<2 or g:GetClassCount(Card.GetCode)<2 then return end
 local sg=aux.SelectUnselectGroup(g,e,tp,2,2,z.pair,1,tp,HINTMSG_TOFIELD)
 for tc in sg:Iter() do z.place(tc,tp,e:GetHandler()) end
end
