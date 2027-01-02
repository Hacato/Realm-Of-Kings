-- Infinite Track Wyrm Draco [R]
Duel.LoadScript("rook_maximum5.lua")
local s,id=GetID()
local M=ROKMaximum5
s.MaximumSide="Right"
s.listed_series={0x1568}
function s.initial_effect(c)
 M.common(c,true)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_TODECK|CATEGORY_DRAW|CATEGORY_HANDES)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1,id)
 e:SetCondition(function(e) return not M.inmode(e:GetHandler()) end)
 e:SetCost(s.cost)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.cf(c) return c:IsSetCard(0x1568) and c:IsMonster() and c:IsAbleToDeckAsCost() and not c:IsType(TYPE_EXTRA) end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.cf,tp,LOCATION_GRAVE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,s.cf,tp,LOCATION_GRAVE,0,1,1,nil)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
 Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function s.op(e,tp)
 if Duel.Draw(tp,1,REASON_EFFECT)>0 then Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_EFFECT|REASON_DISCARD) end
end
