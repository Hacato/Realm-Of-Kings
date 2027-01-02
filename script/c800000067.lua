-- Grayscale Awakening: Eclipse!
-- Scripted by Hacato
local s,id=GetID()
function s.initial_effect(c)
	-- Activate
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)
	-- ATK reduction aura
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetRange(LOCATION_SZONE)
	e1:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e1:SetValue(s.atkval)
	c:RegisterEffect(e1)
	-- Once per turn choice effect
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_DRAW+CATEGORY_TOGRAVE+CATEGORY_LEAVE_GRAVE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.target)
	e2:SetOperation(s.operation)
	c:RegisterEffect(e2)
end
s.listed_series={0x2410}
function s.atkval(e,c)
	if c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsRace(RACE_FIEND) then
		return 0
	end
	return -800
end
function s.grayscale_filter(c)
 return c:IsSetCard(0x2410) and c:IsMonster() and c:IsDiscardable()
end
function s.stfilter(c)
 return c:IsSetCard(0x2410) and c:IsSpellTrap() and not c:IsCode(id) and c:IsSSetable()
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 local b1=Duel.IsExistingMatchingCard(s.grayscale_filter,tp,LOCATION_HAND,0,1,nil) and Duel.IsPlayerCanDraw(tp,1)
 local gy=Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.stfilter),tp,LOCATION_GRAVE,0,1,nil)
 local b2=Duel.IsExistingMatchingCard(function(c) return c:IsDiscardable() and (gy or s.stfilter(c)) end,tp,LOCATION_HAND,0,1,nil)
 if chkc then return e:GetLabel()==1 and chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and s.stfilter(chkc) end
 if chk==0 then return b1 or b2 end
 local op=Duel.SelectEffect(tp,{b1,aux.Stringid(id,1)},{b2,aux.Stringid(id,2)})
 e:SetLabel(op-1)
 if op==1 then
  e:SetCategory(CATEGORY_DRAW);e:SetProperty(0)
  Duel.DiscardHand(tp,s.grayscale_filter,1,1,REASON_COST|REASON_DISCARD)
  Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
 else
  e:SetCategory(CATEGORY_LEAVE_GRAVE);e:SetProperty(EFFECT_FLAG_CARD_TARGET)
  Duel.DiscardHand(tp,function(c) return c:IsDiscardable() and (gy or s.stfilter(c)) end,1,1,REASON_COST|REASON_DISCARD)
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
  local g=Duel.SelectTarget(tp,aux.NecroValleyFilter(s.stfilter),tp,LOCATION_GRAVE,0,1,1,nil)
  Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g,1,0,0)
 end
end
function s.operation(e,tp)
 if e:GetLabel()==0 then Duel.Draw(tp,1,REASON_EFFECT)
 else
  local tc=Duel.GetFirstTarget()
  if tc and tc:IsRelateToEffect(e) and tc:IsSSetable() then Duel.SSet(tp,tc) end
 end
end
