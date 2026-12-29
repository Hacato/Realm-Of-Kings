--Grayling the Grayscale Imp
Duel.LoadScript("grayscale-utility.lua")
local s,id=GetID()
local p=Grayscale
function s.initial_effect(c)
 for _,code in ipairs({EFFECT_CANNOT_BE_LINK_MATERIAL,EFFECT_CANNOT_BE_XYZ_MATERIAL}) do
  local e=p.effect(c,nil,EFFECT_TYPE_SINGLE,code,nil,nil,nil,EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE);e:SetValue(p.linklimit)
 end
 Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,p.lightfiend)
 p.effect(c,0,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,{id,0},CATEGORY_TOGRAVE,nil,nil,s.lockcost,s.mtg,s.mop)
 p.effect(c,1,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_TO_GRAVE,nil,{id,1},CATEGORY_HANDES|CATEGORY_TOHAND|CATEGORY_SEARCH,EFFECT_FLAG_DELAY,nil,s.lockcost,s.thtg,s.thop)
end
s.listed_series={0x2410}
function s.lockcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0 end
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_FIELD);e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON);e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_OATH|EFFECT_FLAG_CLIENT_HINT)
 e1:SetDescription(aux.Stringid(id,3));e1:SetTargetRange(1,0);e1:SetTarget(function(e,c) return not p.lightfiend(c) end)
 e1:SetReset(RESET_PHASE|PHASE_END);Duel.RegisterEffect(e1,tp)
end
function s.mfilter(c) return p.mon(c) and not c:IsCode(id) and c:IsAbleToGrave() end
function s.mtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.mfilter,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
function s.mop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(tp,s.mfilter,tp,LOCATION_DECK,0,1,1,nil)
 if #g>0 then Duel.SendtoGrave(g,REASON_EFFECT) end
end
function s.thfilter(c,tp)
 return p.mon(c) and c:IsLevel(8) and c:IsAbleToHand() and not Duel.IsExistingMatchingCard(Card.IsCode,tp,LOCATION_ONFIELD|LOCATION_GRAVE,0,1,nil,c:GetCode())
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil,tp) end
 Duel.SetOperationInfo(0,CATEGORY_HANDES,nil,0,tp,1);Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp)
 if Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_EFFECT|REASON_DISCARD)==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil,tp)
 if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT);Duel.ConfirmCards(1-tp,g) end
end
