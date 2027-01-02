--Beastborg Fortress
--Designed and scripted by Maren Vale
local s,id=GetID()
local SET_BEASTBORG=0x50b
function s.initial_effect(c)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	--Fusion Summon a Beastborg Fusion from the Extra Deck
	local e2=Fusion.CreateSummonEff{handler=c,fusfilter=s.fusfilter,matfilter=s.matfilter,desc=aux.Stringid(id,0)}
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_FZONE)
	e2:SetCountLimit(1,id)
	c:RegisterEffect(e2)
	--Sacrifice the Fortress to save one Beastborg Fusion from effect destruction
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EFFECT_DESTROY_REPLACE)
	e3:SetRange(LOCATION_FZONE)
	e3:SetTarget(s.reptg)
	e3:SetValue(s.repval)
	e3:SetOperation(s.repop)
	c:RegisterEffect(e3)
end
s.listed_series={SET_BEASTBORG}
function s.fusfilter(c)
	return c:IsSetCard(SET_BEASTBORG)
end
function s.matfilter(c)
	return c:IsLocation(LOCATION_HAND|LOCATION_MZONE) and c:IsAbleToGrave()
end
function s.repfilter(c,tp)
	return c:IsFaceup() and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE)
		and c:IsType(TYPE_FUSION) and c:IsSetCard(SET_BEASTBORG)
		and c:IsReason(REASON_EFFECT) and not c:IsReason(REASON_REPLACE)
end
function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local g=eg:Filter(s.repfilter,nil,tp)
	if chk==0 then
		return #g>0 and not eg:IsContains(c) and not c:IsStatus(STATUS_DESTROY_CONFIRMED)
			and c:IsDestructable(e) and not c:IsReason(REASON_REPLACE)
	end
	if not Duel.SelectYesNo(tp,aux.Stringid(id,1)) then return false end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESREPLACE)
	local tc=g:Select(tp,1,1,nil):GetFirst()
	e:SetLabelObject(tc)
	return tc~=nil
end
function s.repval(e,c)
	return c==e:GetLabelObject()
end
function s.repop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Destroy(e:GetHandler(),REASON_EFFECT|REASON_REPLACE)
	e:SetLabelObject(nil)
end
