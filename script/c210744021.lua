--Forbidden Requiem
local s,id=GetID()
function s.initial_effect(c)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
    --Foolish Extra Deck
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,2))
    e2:SetCategory(CATEGORY_TOGRAVE)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_GRAVE)
    e2:SetCost(s.tgcost)
    e2:SetTarget(s.tgtg)
    e2:SetOperation(s.tgop)
    c:RegisterEffect(e2)
end
s.listed_names={18175965}
s.listed_series={0x52}
function s.thfilter(c)
	return c:IsSetCard(0x52) and c:IsMonster() and c:IsAbleToHand()
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,tp,LOCATION_HAND+LOCATION_ONFIELD)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local hg=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #hg>0 and Duel.SendtoHand(hg,nil,REASON_EFFECT)>0 and hg:IsExists(Card.IsLocation,1,nil,LOCATION_HAND) then
		Duel.ConfirmCards(1-tp,hg)
		Duel.ShuffleHand(tp)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
		local dg=Duel.SelectMatchingCard(tp,Card.IsDestructable,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,1,nil)
		if #dg>0 then
			Duel.BreakEffect()
			Duel.Destroy(dg,REASON_EFFECT)
		end
	end
end

function s.cfilter(c)
	return c:IsSetCard(0x52) and c:IsMonster() and c:IsAbleToGraveAsCost() and (c:IsLocation(LOCATION_HAND+LOCATION_DECK) or c:IsFaceup())
end
function s.check(sg,e,tp,mg)
	return sg:CheckDifferentPropertyBinary(Card.GetAttribute)
end
function s.tgcost(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    local Dscythe=Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,18175965),tp,LOCATION_MZONE,0,1,nil)
    local loc=LOCATION_HAND+LOCATION_ONFIELD
    if Dscythe then loc=loc+LOCATION_DECK end
    local rg=Duel.GetMatchingGroup(s.cfilter,tp,loc,0,nil)
	if chk==0 then return c:IsAbleToRemoveAsCost() and aux.SelectUnselectGroup(rg,e,tp,1,#rg,s.check,0) end
    if Duel.Remove(c,POS_FACEUP,REASON_COST)>0 then
        local g=aux.SelectUnselectGroup(rg,e,tp,1,#rg,s.check,1,tp,HINTMSG_TOGRAVE)
        Duel.SendtoGrave(g,REASON_COST)
    end
end
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToGrave,tp,0,LOCATION_EXTRA,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,1-tp,LOCATION_EXTRA)
end
function s.attrcount(g)
    -- Maximum number of monsters that can be assigned pairwise distinct attributes.
    local dp={[0]=true}
    for c in g:Iter() do
        local nextdp={}
        for mask in pairs(dp) do
            nextdp[mask]=true
            local bits=c:GetAttribute()&0x7f
            for i=0,6 do
                local b=1<<i
                if bits&b~=0 and mask&b==0 then nextdp[mask|b]=true end
            end
        end
        dp=nextdp
    end
    local best=0
    for mask in pairs(dp) do
        local n=0
        for i=0,6 do if mask&(1<<i)~=0 then n=n+1 end end
        best=math.max(best,n)
    end
    return best
end
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
    local all=Duel.GetFieldGroup(tp,0,LOCATION_EXTRA)
    if #all==0 then return end
    Duel.ConfirmCards(tp,all)
    local rg=all:Filter(Card.IsAbleToGrave,nil)
    local g=Duel.GetMatchingGroup(function(c) return c:IsMonster() and c:IsSetCard(0x52) end,tp,LOCATION_GRAVE,0,nil)
    local ct=s.attrcount(g)
    local tg=Group.CreateGroup()
    while ct>0 and #rg>0 do
        if #tg>0 and not Duel.SelectYesNo(tp,aux.Stringid(id,1)) then break end
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
        local tc=rg:Select(tp,1,1,nil):GetFirst()
        if not tc then break end
        for _,code in ipairs({tc:GetCode()}) do rg:Remove(Card.IsCode,nil,code) end
        rg:RemoveCard(tc)
        tg:AddCard(tc)
        ct=ct-1
    end
    if #tg>0 then Duel.SendtoGrave(tg,REASON_EFFECT) end
    Duel.ShuffleExtra(1-tp)
end
